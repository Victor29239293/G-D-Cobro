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

  it('historial: reemplaza el abono de migración por los pagos detallados sin cambiar el saldo', async () => {
    const cliente = cedula();
    const res = (
      await http().post('/api/importacion/creditos').set(secretaria).send({ filas: [fila({ cedula: cliente })] }).expect(200)
    ).body;
    const numero = res.resultados[0].creditoNumero;
    const lista = (await http().get(`/api/creditos?q=${numero}`).set(secretaria).expect(200)).body;
    const creditoId = lista.datos.find((c: { numero: number }) => c.numero === numero).id;
    const cartilla = async () => (await http().get(`/api/creditos/${creditoId}`).set(secretaria).expect(200)).body;
    const historial = (filas: Record<string, unknown>[], simular = false) =>
      http().post('/api/importacion/historial').set(secretaria).send({ simular, filas }).expect(200);
    // La cartilla daba por pagado 120 (480 − 360); el historial detalla 80.
    const pagos = [
      { numeroCredito: numero, cedula: cliente, fecha: '2026-09-15', monto: '40', recibo: '0001' },
      { numeroCredito: numero, fecha: '2026-10-15', monto: '40', formaPago: 'TRANSFERENCIA' },
    ];

    const simulado = (await historial(pagos, true)).body;
    expect(simulado.correctas).toBe(2);
    expect((await cartilla()).abonos).toHaveLength(1);

    const r = (await historial(pagos)).body;
    expect(r.correctas).toBe(2);
    const c = await cartilla();
    expect(c.saldo).toBe('360');
    const registrados = c.abonos.filter((a: { estado: string }) => a.estado === 'REGISTRADO');
    expect(registrados.map((a: { numeroRecibo: string; monto: string }) => [a.numeroRecibo, a.monto])).toEqual([
      [`MIG-${numero}-2`, '40'],
      [`HIS-${numero}-0001`, '40'],
      [`HIS-${numero}-20261015-1`, '40'],
    ]);
    expect(c.abonos.find((a: { numeroRecibo: string }) => a.numeroRecibo === `MIG-${numero}`).estado).toBe('ANULADO');

    // Repetir el archivo no duplica nada.
    const repetido = (await historial(pagos)).body;
    expect(repetido.duplicadas).toBe(2);
    expect((await cartilla()).saldo).toBe('360');

    // Más pagos que lo que la cartilla daba por pagado: se rechaza el crédito entero.
    const excedido = (await historial([{ numeroCredito: numero, fecha: '2026-11-15', monto: '50' }])).body;
    expect(excedido.errores[0].error).toMatch(/más de lo que la cartilla daba por pagado/);

    const cedulaMala = (await historial([{ numeroCredito: numero, cedula: '0000000001', fecha: '2026-11-15', monto: '10' }])).body;
    expect(cedulaMala.errores[0].error).toMatch(/no es la del cliente/);
  });

  it('digitar cartilla: crea el crédito con todos sus pagos en una sola operación', async () => {
    const { saldoActual: _, ...datos } = fila();
    const numero = 800000 + Math.floor(Math.random() * 100000);
    const cartilla = (extra: Record<string, unknown>) =>
      http().post('/api/importacion/cartilla').set(secretaria).send({ ...datos, cedula: cedula(), ...extra });
    const pagos = [
      { fecha: '2026-09-01', monto: '40', recibo: '101' },
      { fecha: '2026-10-01', monto: '40' },
      { fecha: '2026-10-01', monto: '20', formaPago: 'TRANSFERENCIA' },
    ];

    const creado = (await cartilla({ numeroCredito: numero, pagos }).expect(201)).body;
    expect(creado).toMatchObject({ numero, saldo: '380.00' });
    const detalle = (await http().get(`/api/creditos/${creado.id}`).set(secretaria).expect(200)).body;
    expect(detalle.abonos.map((a: { numeroRecibo: string }) => a.numeroRecibo)).toEqual([
      `HIS-${numero}-101`,
      `HIS-${numero}-20261001-1`,
      `HIS-${numero}-20261001-2`,
    ]);

    // Una cartilla ya pagada también se registra, como cancelada.
    const pagada = (await cartilla({ plazo: 2, pagos: [{ fecha: '2026-09-01', monto: '80' }] }).expect(201)).body;
    expect(pagada).toMatchObject({ saldo: '0.00', estado: 'CANCELADO' });

    const excedida = (await cartilla({ plazo: 1, pagos: [{ fecha: '2026-09-01', monto: '50' }] }).expect(400)).body;
    expect(excedida.message).toMatch(/más que plazo × cuota/);
    const repetida = (await cartilla({ numeroCredito: numero, pagos: [] }).expect(400)).body;
    expect(repetida.message).toMatch(/Ya existe el crédito/);
    const futura = (await cartilla({ pagos: [{ fecha: '2099-01-01', monto: '10' }] }).expect(400)).body;
    expect(futura.message).toMatch(/Pago 1: la fecha 2099-01-01 es futura/);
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
