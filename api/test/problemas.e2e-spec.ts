/**
 * Problemas en la ruta: el cobrador reporta sin conexión (vía sincronización),
 * el supervisor lo atiende y el cobrador ve la respuesta en la siguiente bajada.
 */
import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { configurar } from '../src/configurar.js';

describe('Problemas en la ruta (e2e)', () => {
  let app: INestApplication<App>;
  let admin: string;
  let secretaria: string;
  let cobrador: string;
  let otroCobrador: string;
  let clienteId: string;
  const problemaId = randomUUID();
  const http = () => request(app.getHttpServer());
  const auth = (token: string) => ({ Authorization: `Bearer ${token}` });

  const login = async (usuario: string, clave: string) =>
    (await http().post('/api/auth/login').send({ usuario, clave }).expect(200)).body.accessToken as string;

  const subir = (token: string, problemas: unknown[]) =>
    http().post('/api/sync/subida').set(auth(token)).send({ abonos: [], visitas: [], problemas }).expect(200);

  beforeAll(async () => {
    const modulo = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = configurar(modulo.createNestApplication());
    await app.init();
    admin = await login('admin', 'admin123');
    secretaria = await login('secretaria', 'secre123');
    cobrador = await login('cobrador1', 'cobra123');
    otroCobrador = await login('cobrador2', 'cobra123');

    const rutas = (await http().get('/api/rutas').set(auth(secretaria)).expect(200)).body;
    const ruta1 = rutas.find((r: { nombre: string }) => r.nombre === 'Ruta 1');
    clienteId = (
      await http()
        .post('/api/clientes')
        .set(auth(secretaria))
        .send({
          cedula: String(Date.now() + 7).slice(-10),
          nombres: 'Pedro',
          apellidos: 'Problema',
          direccion: 'Calle 9',
          sectorId: ruta1.sectores[0].id,
        })
        .expect(201)
    ).body.id;
  });

  afterAll(async () => {
    await app.close();
  });

  const reporte = () => ({
    id: problemaId,
    clienteId,
    tipo: 'NO_UBICADO',
    descripcion: 'La casa está cerrada y los vecinos dicen que se mudó',
    fechaHora: new Date().toISOString(),
    latitud: -2.13,
    longitud: -79.59,
  });

  it('el cobrador reporta por la subida y reenviar no duplica', async () => {
    expect((await subir(cobrador, [reporte()])).body.problemas).toEqual([{ id: problemaId, estado: 'APLICADO' }]);
    expect((await subir(cobrador, [reporte()])).body.problemas).toEqual([{ id: problemaId, estado: 'DUPLICADO' }]);
  });

  it('un cobrador de otra ruta no puede reportar sobre ese cliente', async () => {
    const r = await subir(otroCobrador, [{ ...reporte(), id: randomUUID() }]);
    expect(r.body.problemas[0].estado).toBe('RECHAZADO');
  });

  it('solo administración ve la bandeja de problemas', async () => {
    await http().get('/api/problemas').set(auth(cobrador)).expect(403);
    const lista = (await http().get('/api/problemas?estado=ABIERTO').set(auth(admin)).expect(200)).body;
    const p = lista.find((x: { id: string }) => x.id === problemaId);
    expect(p.cliente.apellidos).toBe('Problema');
    expect(p.cliente.sector.ruta.nombre).toBe('Ruta 1');
    expect(p.cobrador.usuario.nombre).toBe('Cobrador 1');
  });

  it('el supervisor lo atiende; resolver exige decir qué se hizo', async () => {
    const url = `/api/problemas/${problemaId}/estado`;
    await http().patch(url).set(auth(cobrador)).send({ estado: 'EN_PROCESO' }).expect(403);
    await http().patch(url).set(auth(admin)).send({ estado: 'EN_PROCESO' }).expect(200);
    await http().patch(url).set(auth(admin)).send({ estado: 'RESUELTO' }).expect(400);
    const r = (
      await http().patch(url).set(auth(admin)).send({ estado: 'RESUELTO', resolucion: 'Nueva dirección: Calle 12 y Av. 5' }).expect(200)
    ).body;
    expect(r.estado).toBe('RESUELTO');
    expect(r.atendidoPor.nombre).toBe('Administrador');
  });

  it('el cobrador recibe la resolución en la bajada', async () => {
    const b = (await http().get('/api/sync/bajada').set(auth(cobrador)).expect(200)).body;
    const p = b.problemas.find((x: { id: string }) => x.id === problemaId);
    expect(p.estado).toBe('RESUELTO');
    expect(p.resolucion).toBe('Nueva dirección: Calle 12 y Av. 5');
    const otro = (await http().get('/api/sync/bajada').set(auth(otroCobrador)).expect(200)).body;
    expect(otro.problemas.some((x: { id: string }) => x.id === problemaId)).toBe(false);
  });
});
