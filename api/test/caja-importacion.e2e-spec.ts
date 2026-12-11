/** Carga inicial desde Excel y cuadre de caja, contra PostgreSQL con los datos del seed. */
import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import type { App } from 'supertest/types.js';
import { AppModule } from '../src/app.module.js';
import { configurar } from '../src/configurar.js';

describe('Importación y cuadre de caja (e2e)', () => {
  let app: INestApplication<App>;
  let secretaria: Record<string, string>;
  let cobrador: Record<string, string>;
  const http = () => request(app.getHttpServer());
  const cedula = () => String(1e9 + Math.floor(Math.random() * 8e9)).slice(0, 10);

  beforeAll(async () => {
    const modulo = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = configurar(modulo.createNestApplication());
    await app.init();
    const login = async (usuario: string, clave: string) => ({
      Authorization: `Bearer ${(await http().post('/api/auth/login').send({ usuario, clave })).body.accessToken}`,
    });
    secretaria = await login('secretaria', 'secre123');
    cobrador = await login('cobrador1', 'cobra123');
  });

  afterAll(() => app.close());

  const fila = (extra: Record<string, unknown> = {}) => ({
    cedula: cedula(),
    nombres: 'José',
    apellidos: 'Importado',
    direccion: 'Barrio Centro',
    ruta: 'ruta 1',
    sector: 'Sector Nuevo',
    fechaCredito: '2026-08-15',
    articulo: 'Lavadora',
    marca: 'LG',
    modelo: 'WT-17',
    serie: 'LG123',
    plazo: 12,
    cuotaMensual: '40',
    frecuencia: 'QUINCENAL',
    saldoActual: '360.00',
    ...extra,
  });

  it('simula sin guardar y reporta errores por fila', async () => {
    const res = (
      await http()
        .post('/api/importacion/creditos')
        .set(secretaria)
        .send({ simular: true, filas: [fila(), fila({ ruta: 'Ruta 9' }), fila({ saldoActual: '999' })] })
        .expect(200)
    ).body;
    expect(res.correctas).toBe(1);
    expect(res.errores.map((e: { fila: number }) => e.fila)).toEqual([3, 4]);
  });

  it('importa: lo ya pagado queda como abono de migración aplicado a las cuotas más antiguas', async () => {
    const res = (await http().post('/api/importacion/creditos').set(secretaria).send({ filas: [fila()] }).expect(200)).body;
    expect(res.correctas).toBe(1);
    const numero = res.resultados[0].creditoNumero;
    const lista = (await http().get(`/api/creditos?q=${numero}`).set(secretaria).expect(200)).body;
    const credito = lista.datos.find((c: { numero: number }) => c.numero === numero);
    const cartilla = (await http().get(`/api/creditos/${credito.id}`).set(secretaria).expect(200)).body;
    expect(cartilla.saldo).toBe('360');
    expect(cartilla.abonos[0].numeroRecibo).toBe(`MIG-${numero}`);
    expect(cartilla.cuotas.slice(0, 3).every((c: { estado: string }) => c.estado === 'PAGADA')).toBe(true);
    expect(cartilla.cliente.sector.nombre).toBe('Sector Nuevo');
  });

  it('cuadre: compara el efectivo cobrado con lo entregado', async () => {
    const res = (await http().post('/api/importacion/creditos').set(secretaria).send({ filas: [fila({ sector: 'Sector A' })] })).body;
    const lista = (await http().get(`/api/creditos?q=${res.resultados[0].creditoNumero}`).set(secretaria)).body;
    const creditoId = lista.datos[0].id;

    const bajada = (await http().get('/api/sync/bajada').set(cobrador).expect(200)).body;
    const siguiente = bajada.cobrador.ultimoRecibo + 1;
    const hoy = new Date(Date.now() - 5 * 3600 * 1000).toISOString().slice(0, 10);
    await http()
      .post('/api/sync/subida')
      .set(cobrador)
      .send({
        abonos: [
          { id: randomUUID(), creditoId, monto: '20.00', fechaHora: new Date().toISOString(), numeroRecibo: `R1-${siguiente}` },
          {
            id: randomUUID(),
            creditoId,
            monto: '5.00',
            formaPago: 'TRANSFERENCIA',
            fechaHora: new Date().toISOString(),
            numeroRecibo: `R1-${siguiente + 1}`,
          },
        ],
      })
      .expect(200);
    // Pago en oficina: va aparte, no a la caja del cobrador.
    await http()
      .post('/api/abonos')
      .set(secretaria)
      .send({ id: randomUUID(), creditoId, monto: '7.00', fechaHora: new Date().toISOString() })
      .expect(201);

    const cuadre = (await http().get(`/api/caja/cuadre?fecha=${hoy}`).set(secretaria).expect(200)).body;
    const filaR1 = cuadre.filas.find((f: { cobrador: { prefijoRecibo: string } }) => f.cobrador.prefijoRecibo === 'R1');
    expect(Number(filaR1.totalEfectivo)).toBeGreaterThanOrEqual(20);
    expect(Number(filaR1.totalTransferencia)).toBeGreaterThanOrEqual(5);
    expect(filaR1.abonos.every((a: { cobradorId: string | null }) => a.cobradorId !== null)).toBe(true);
    expect(cuadre.oficina.cantidadAbonos).toBeGreaterThanOrEqual(1);
    expect(Number(cuadre.oficina.totalEfectivo)).toBeGreaterThanOrEqual(7);
    expect(cuadre.oficina.abonos.every((a: { cobradorId: string | null }) => a.cobradorId === null)).toBe(true);

    await http().get(`/api/caja/cuadre?fecha=${hoy}`).set(cobrador).expect(403);
  });
});
