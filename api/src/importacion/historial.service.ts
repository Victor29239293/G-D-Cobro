import { Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { AbonosService } from '../abonos/abonos.service.js';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { CreditosService } from '../creditos/creditos.service.js';
import { aCentavos, aDecimal } from '../dominio/dinero.js';
import { hoyEnEcuador } from '../dominio/fechas.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { FilaHistorialDto, ImportarHistorialDto } from './importacion.dto.js';

type ResultadoFila = {
  fila: number;
  estado: 'OK' | 'DUPLICADO' | 'ERROR';
  creditoNumero: number;
  error?: string;
};

/** Un pago de cartilla con su fila de origen (para los mensajes de error). */
export type PagoCartilla = Pick<
  FilaHistorialDto,
  'fecha' | 'monto' | 'recibo' | 'formaPago' | 'observacion' | 'cedula'
> & { fila: number };

type PagoNumerado = PagoCartilla & { recibo: string };

export class ErrorCredito extends Error {}

/**
 * Valida los pagos de un crédito y les asigna el número de recibo con el que se
 * reconocen si se vuelven a cargar: HIS-<crédito>-<recibo de papel>, o sin recibo
 * HIS-<crédito>-<AAAAMMDD>-<orden en el día>. Los devuelve ordenados por fecha.
 */
export function prepararPagos(
  numero: number,
  fechaCredito: string,
  cedulaCliente: string,
  pagos: PagoCartilla[],
): PagoNumerado[] {
  const hoy = hoyEnEcuador().toISOString().slice(0, 10);
  const porDia = new Map<string, number>();
  const resultado: PagoNumerado[] = [];
  for (const f of [...pagos].sort((a, b) => a.fecha.localeCompare(b.fecha))) {
    const fecha = f.fecha.slice(0, 10);
    if (f.cedula && f.cedula.trim() !== cedulaCliente)
      throw new ErrorCredito(
        `Fila ${f.fila}: la cédula ${f.cedula} no es la del cliente del crédito ${numero}`,
      );
    if (aCentavos(f.monto) <= 0)
      throw new ErrorCredito(`Fila ${f.fila}: el monto debe ser mayor a 0`);
    if (fecha < fechaCredito)
      throw new ErrorCredito(
        `Fila ${f.fila}: el pago (${fecha}) es anterior al crédito (${fechaCredito})`,
      );
    if (fecha > hoy)
      throw new ErrorCredito(`Fila ${f.fila}: la fecha ${fecha} es futura`);
    const k = (porDia.get(fecha) ?? 0) + 1;
    porDia.set(fecha, k);
    const recibo = f.recibo?.trim()
      ? `HIS-${numero}-${f.recibo.trim()}`
      : `HIS-${numero}-${fecha.replaceAll('-', '')}-${k}`;
    if (resultado.some((x) => x.recibo === recibo))
      throw new ErrorCredito(
        `Fila ${f.fila}: el recibo ${f.recibo} está repetido`,
      );
    resultado.push({ ...f, fecha, recibo });
  }
  return resultado;
}
/** Se lanza al final de una simulación para deshacer la transacción. */
class Simulacion extends Error {
  constructor(readonly resultado: ResultadoFila[]) {
    super('simulación');
  }
}

/**
 * Historial de pagos de las cartillas de papel. Cada pago se registra como un
 * abono con su fecha real y se reparte en las cuotas como cualquier otro.
 *
 * La carga inicial resume lo ya pagado en un abono de migración (MIG-<número>);
 * al importar el historial ese abono se anula y en su lugar quedan los pagos
 * detallados. Si el historial suma menos, la diferencia queda como un abono
 * "sin detalle" para que el saldo siga siendo el de la cartilla.
 */
@Injectable()
export class HistorialService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly creditos: CreditosService,
    private readonly abonos: AbonosService,
  ) {}

  async importar(dto: ImportarHistorialDto, usuario: UsuarioSesion) {
    // Agrupa por crédito conservando el número de fila del Excel (1 = encabezados).
    const porCredito = new Map<
      number,
      (FilaHistorialDto & { fila: number })[]
    >();
    for (const [i, f] of dto.filas.entries()) {
      const lista = porCredito.get(f.numeroCredito) ?? [];
      lista.push({ ...f, fila: i + 2 });
      porCredito.set(f.numeroCredito, lista);
    }

    const resultados: ResultadoFila[] = [];
    for (const [numero, filas] of porCredito) {
      try {
        const r = await this.prisma.$transaction(
          async (tx) => {
            const res = await this.importarCredito(numero, filas, usuario, tx);
            if (dto.simular) throw new Simulacion(res);
            return res;
          },
          { timeout: 60_000 },
        );
        resultados.push(...r);
      } catch (e) {
        if (e instanceof Simulacion) {
          // La simulación pasó: se informa como si se hubiera guardado.
          resultados.push(...e.resultado);
          continue;
        }
        const error = (e as Error).message;
        resultados.push(
          ...filas.map((f) => ({
            fila: f.fila,
            estado: 'ERROR' as const,
            creditoNumero: numero,
            error,
          })),
        );
      }
    }
    resultados.sort((a, b) => a.fila - b.fila);
    return {
      total: resultados.length,
      correctas: resultados.filter((r) => r.estado === 'OK').length,
      duplicadas: resultados.filter((r) => r.estado === 'DUPLICADO').length,
      creditos: porCredito.size,
      errores: resultados.filter((r) => r.estado === 'ERROR'),
    };
  }

  private async importarCredito(
    numero: number,
    filasCredito: PagoCartilla[],
    usuario: UsuarioSesion,
    tx: Prisma.TransactionClient,
  ): Promise<ResultadoFila[]> {
    const credito = await tx.credito.findUnique({
      where: { numero },
      include: { cliente: { select: { cedula: true } } },
    });
    if (!credito)
      throw new ErrorCredito(`No existe el crédito número ${numero}`);
    if (credito.estado === 'ANULADO')
      throw new ErrorCredito(`El crédito ${numero} está anulado`);

    const fechaCredito = credito.fechaCredito.toISOString().slice(0, 10);
    const filas = prepararPagos(
      numero,
      fechaCredito,
      credito.cliente.cedula,
      filasCredito,
    );

    await tx.$queryRaw`SELECT id FROM credito WHERE id = ${credito.id}::uuid FOR UPDATE`;
    const existentes = new Set(
      (
        await tx.abono.findMany({
          where: { numeroRecibo: { in: filas.map((f) => f.recibo) } },
          select: { numeroRecibo: true },
        })
      ).map((a) => a.numeroRecibo),
    );
    const nuevas = filas.filter((f) => !existentes.has(f.recibo));
    const sumaNuevas = nuevas.reduce((s, f) => s + aCentavos(f.monto), 0);

    // Abonos de migración vigentes: lo que la carga inicial dio por pagado sin detalle.
    const migracion = await tx.abono.findMany({
      where: {
        creditoId: credito.id,
        estado: 'REGISTRADO',
        numeroRecibo: { startsWith: `MIG-${numero}` },
      },
      include: { aplicaciones: true },
    });
    const pagadoSinDetalle = migracion.reduce(
      (s, a) => s + aCentavos(a.monto),
      0,
    );

    if (migracion.length && nuevas.length) {
      if (sumaNuevas > pagadoSinDetalle)
        throw new ErrorCredito(
          `Los pagos nuevos del historial suman ${aDecimal(sumaNuevas)}, más de lo que la cartilla daba por pagado (${aDecimal(pagadoSinDetalle)}). Revise el saldo o los montos.`,
        );
      await this.anularMigracion(migracion, usuario, tx);
    }

    await this.registrarPagos(credito.id, nuevas, usuario, tx);

    const diferencia = pagadoSinDetalle - sumaNuevas;
    if (migracion.length && nuevas.length && diferencia > 0) {
      const anteriores = await tx.abono.count({
        where: { numeroRecibo: { startsWith: `MIG-${numero}` } },
      });
      await this.abonos.registrarEnTx(
        {
          id: randomUUID(),
          creditoId: credito.id,
          monto: aDecimal(diferencia),
          fechaHora: new Date(`${fechaCredito}T17:00:00Z`).toISOString(),
          numeroRecibo: `MIG-${numero}-${anteriores + 1}`,
          observacion:
            'Pagos anteriores sin detalle (diferencia entre la cartilla y el historial)',
        },
        usuario,
        tx,
      );
    }

    return filas.map((f) => ({
      fila: f.fila,
      estado: existentes.has(f.recibo) ? 'DUPLICADO' : 'OK',
      creditoNumero: numero,
    }));
  }

  /** Registra pagos ya preparados (ver prepararPagos), del más antiguo al más reciente. */
  async registrarPagos(
    creditoId: string,
    pagos: PagoNumerado[],
    usuario: UsuarioSesion,
    tx: Prisma.TransactionClient,
  ) {
    for (const f of pagos) {
      await this.abonos.registrarEnTx(
        {
          id: randomUUID(),
          creditoId,
          monto: aDecimal(aCentavos(f.monto)),
          formaPago: f.formaPago,
          // Mediodía en Ecuador: el pago cae en su día en cualquier reporte.
          fechaHora: new Date(`${f.fecha}T17:00:00Z`).toISOString(),
          numeroRecibo: f.recibo,
          observacion:
            f.observacion?.trim() || 'Historial de cartilla de papel',
        },
        usuario,
        tx,
      );
    }
  }

  /** Anula (no borra) los abonos de migración y devuelve su valor a las cuotas. */
  private async anularMigracion(
    abonos: Prisma.AbonoGetPayload<{ include: { aplicaciones: true } }>[],
    usuario: UsuarioSesion,
    tx: Prisma.TransactionClient,
  ) {
    for (const abono of abonos) {
      for (const a of abono.aplicaciones) {
        await tx.cuota.update({
          where: { id: a.cuotaId },
          data: { valorPagado: { decrement: a.monto } },
        });
      }
      await tx.abono.update({
        where: { id: abono.id },
        data: {
          estado: 'ANULADO',
          anuladoPorId: usuario.sub,
          anuladoEn: new Date(),
          motivoAnulacion: 'Reemplazado por el historial de pagos detallado',
        },
      });
    }
    const creditoId = abonos[0].creditoId;
    await tx.credito.updateMany({
      where: { id: creditoId, estado: 'CANCELADO' },
      data: { estado: 'VIGENTE' },
    });
    await this.creditos.recalcular(creditoId, tx);
  }
}
