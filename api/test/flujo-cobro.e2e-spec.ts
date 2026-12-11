/**
 * Flujo completo contra una base PostgreSQL real (DATABASE_URL con los datos del seed):
 * crear cliente y crédito 12 × $40, cobrar sin conexión, reintentar sin duplicar, anular.
 */
import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { configurar } from '../src/configurar.js';

describe('Flujo de cobro (e2e)', () => {
  let app: INestApplication<App>;
  let secretaria: string;
  let cobrador: string;
  let otroCobrador: string;
  let creditoId: string;
  let clienteId: string;
  const http = () => request(app.getHttpServer());

  const login = async (usuario: string, clave: string) =>
    (await http().post('/api/auth/login').send({ usuario, clave }).expect(200)).body.accessToken as string;

  beforeAll(async () => {
    const modulo = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = configurar(modulo.createNestApplication());
    await app.init();
    secretaria = await login('secretaria', 'secre123');
    cobrador = await login('cobrador1', 'cobra123');
    otroCobrador = await login('cobrador2', 'cobra123');
  });

  afterAll(async () => {
    await app.close();
  });

  it('rechaza peticiones sin token y claves incorrectas', async () => {
    await http().get('/api/clientes').expect(401);
    await http().post('/api/auth/login').send({ usuario: 'secretaria', clave: 'malaclave' }).expect(401);
  });

  it('la secretaría registra cliente, artículo y crédito 12 × $40', async () => {
    const auth = { Authorization: `Bearer ${secretaria}` };
    const rutas = (await http().get('/api/rutas').set(auth).expect(200)).body;
    const ruta1 = rutas.find((r: { nombre: string }) => r.nombre === 'Ruta 1');
    const cedula = String(Date.now()).slice(-10);

    clienteId = (
      await http()
        .post('/api/clientes')
        .set(auth)
        .send({ cedula, nombres: 'María', apellidos: 'Prueba', direccion: 'Calle 1', sectorId: ruta1.sectores[0].id })
        .expect(201)
    ).body.id;

    const articulo = (
      await http().post('/api/articulos').set(auth).send({ descripcion: 'Refrigeradora', marca: 'Indurama', modelo: 'RI-480' }).expect(201)
    ).body;

    // Precios que no cuadran con plazo × cuota se rechazan.
    await http()
      .post('/api/creditos')
      .set(auth)
      .send({
        clienteId,
        fechaCredito: '2026-11-10',
        plazo: 12,
        valorCuotaMensual: '40.00',
        frecuencia: 'SEMANAL',
        detalles: [{ articuloId: articulo.id, serie: 'SN-1', precio: '400.00' }],
      })
      .expect(400);

    const credito = (
      await http()
        .post('/api/creditos')
        .set(auth)
        .send({
          clienteId,
          fechaCredito: '2026-11-10',
          plazo: 12,
          valorCuotaMensual: '40.00',
          frecuencia: 'SEMANAL',
          detalles: [{ articuloId: articulo.id, serie: 'SN-1', precio: '480.00' }],
        })
        .expect(201)
    ).body;
    creditoId = credito.id;
    expect(credito.saldo).toBe('480');

    const cartilla = (await http().get(`/api/creditos/${creditoId}`).set(auth).expect(200)).body;
    expect(cartilla.cuotas).toHaveLength(12);
    expect(cartilla.resumen.valorPorVisita).toBe('10.00');
  });

  it('el cobrador ve su ruta en la bajada, y otro cobrador no ve ese crédito', async () => {
    const bajada = (await http().get('/api/sync/bajada').set({ Authorization: `Bearer ${cobrador}` }).expect(200)).body;
    expect(bajada.cobrador.prefijoRecibo).toBe('R1');
    expect(bajada.creditos.some((c: { id: string }) => c.id === creditoId)).toBe(true);

    await http().get(`/api/creditos/${creditoId}`).set({ Authorization: `Bearer ${otroCobrador}` }).expect(404);
    await http().get('/api/sync/bajada').set({ Authorization: `Bearer ${secretaria}` }).expect(403);
  });

  it('la subida es idempotente: reenviar el mismo abono no lo duplica', async () => {
    const auth = { Authorization: `Bearer ${cobrador}` };
    const abono = {
      id: randomUUID(),
      creditoId,
      monto: '10.00',
      fechaHora: new Date().toISOString(),
      numeroRecibo: `R1-${Math.floor(Math.random() * 1e8)}`,
    };
    const visita = { id: randomUUID(), clienteId, creditoId, fechaHora: new Date().toISOString(), resultado: 'PAGO', abonoId: abono.id };

    const primera = (await http().post('/api/sync/subida').set(auth).send({ abonos: [abono], visitas: [visita] }).expect(200)).body;
    expect(primera.abonos[0].estado).toBe('APLICADO');
    expect(primera.visitas[0].estado).toBe('APLICADO');
    expect(primera.creditos[0].saldo).toBe('470');

    const segunda = (await http().post('/api/sync/subida').set(auth).send({ abonos: [abono], visitas: [visita] }).expect(200)).body;
    expect(segunda.abonos[0].estado).toBe('DUPLICADO');
    expect(segunda.creditos[0].saldo).toBe('470');

    const excedido = { ...abono, id: randomUUID(), monto: '500.00', numeroRecibo: `R1-${Math.floor(Math.random() * 1e8)}` };
    const tercera = (await http().post('/api/sync/subida').set(auth).send({ abonos: [excedido] }).expect(200)).body;
    expect(tercera.abonos[0].estado).toBe('RECHAZADO');
  });

  it('el cobrador no puede anular; la secretaría sí y el saldo se restituye', async () => {
    const abonos = (await http().get(`/api/abonos?creditoId=${creditoId}`).set({ Authorization: `Bearer ${secretaria}` }).expect(200)).body;
    const id = abonos[0].id;
    await http().post(`/api/abonos/${id}/anular`).set({ Authorization: `Bearer ${cobrador}` }).send({ motivo: 'Error de digitación' }).expect(403);
    await http().post(`/api/abonos/${id}/anular`).set({ Authorization: `Bearer ${secretaria}` }).send({ motivo: 'Error de digitación' }).expect(201);
    const cartilla = (await http().get(`/api/creditos/${creditoId}`).set({ Authorization: `Bearer ${secretaria}` }).expect(200)).body;
    expect(cartilla.saldo).toBe('480');
    expect(cartilla.cuotas[0].valorPagado).toBe('0');
  });

  it('un cobrador desactivado en la web ya no puede sincronizar', async () => {
    const admin = { Authorization: `Bearer ${await login('admin', 'admin123')}` };
    const sufijo = String(Date.now()).slice(-6);
    const rutas = (await http().get('/api/rutas').set(admin).expect(200)).body;
    const nuevo = (
      await http()
        .post('/api/usuarios')
        .set(admin)
        .send({
          nombre: 'Temporal',
          usuario: `temp${sufijo}`,
          clave: 'clave123',
          rol: 'COBRADOR',
          cobrador: { cedula: `11${sufijo}00`, prefijoRecibo: `T${sufijo.slice(-4)}`, rutaId: rutas[0].id },
        })
        .expect(201)
    ).body;
    const token = { Authorization: `Bearer ${await login(`temp${sufijo}`, 'clave123')}` };
    await http().get('/api/sync/bajada').set(token).expect(200);
    await http().patch(`/api/usuarios/${nuevo.id}`).set(admin).send({ estado: 'INACTIVO' }).expect(200);
    await http().get('/api/sync/bajada').set(token).expect(401);
    // Reactivarlo no revive el token anterior.
    await http().patch(`/api/usuarios/${nuevo.id}`).set(admin).send({ estado: 'ACTIVO' }).expect(200);
    await http().get('/api/sync/bajada').set(token).expect(401);
  });

  it('cambiar la clave anula las sesiones abiertas y cambiar la ruta se aplica sin volver a entrar', async () => {
    const admin = { Authorization: `Bearer ${await login('admin', 'admin123')}` };
    const sufijo = String(Date.now()).slice(-6);
    const rutas = (await http().get('/api/rutas').set(admin).expect(200)).body;
    const nuevo = (
      await http()
        .post('/api/usuarios')
        .set(admin)
        .send({
          nombre: 'Temporal',
          usuario: `tclave${sufijo}`,
          clave: 'clave123',
          rol: 'COBRADOR',
          cobrador: { cedula: `12${sufijo}00`, prefijoRecibo: `C${sufijo.slice(-4)}`, rutaId: rutas[0].id },
        })
        .expect(201)
    ).body;
    const token = { Authorization: `Bearer ${await login(`tclave${sufijo}`, 'clave123')}` };

    await http().patch(`/api/usuarios/${nuevo.id}`).set(admin).send({ rutaId: rutas[1].id }).expect(200);
    expect((await http().get('/api/auth/yo').set(token).expect(200)).body.rutaId).toBe(rutas[1].id);

    await http().patch(`/api/usuarios/${nuevo.id}`).set(admin).send({ clave: 'otraclave456' }).expect(200);
    await http().get('/api/auth/yo').set(token).expect(401);
    const nuevoToken = { Authorization: `Bearer ${await login(`tclave${sufijo}`, 'otraclave456')}` };
    await http().get('/api/auth/yo').set(nuevoToken).expect(200);
  });
});
