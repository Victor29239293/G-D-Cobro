import { BadRequestException, Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { AbonosService } from '../abonos/abonos.service.js';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { CreditosService } from '../creditos/creditos.service.js';
import { aCentavos, aDecimal } from '../dominio/dinero.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  ErrorCredito,
  HistorialService,
  prepararPagos,
} from './historial.service.js';
import {
  DigitarCartillaDto,
  FilaImportacionDto,
  ImportarCreditosDto,
} from './importacion.dto.js';

type ResultadoFila = {
  fila: number;
  estado: 'OK' | 'ERROR';
  creditoNumero?: number;
  error?: string;
};

class ErrorFila extends Error {}

/**
 * Carga inicial desde la plantilla de Excel (la web la convierte a JSON).
 * Cada fila es un crédito vigente; lo ya pagado (financiado − saldo actual)
 * se registra como un abono de migración, así las cuotas quedan al día.
 */
@Injectable()
export class ImportacionService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly creditos: CreditosService,
    private readonly abonos: AbonosService,
    private readonly historial: HistorialService,
  ) {}

  async importar(dto: ImportarCreditosDto, usuario: UsuarioSesion) {
    const rutas = await this.prisma.ruta.findMany();
    const resultados: ResultadoFila[] = [];

    for (const [i, fila] of dto.filas.entries()) {
      const numeroFila = i + 2; // fila 1 = encabezados en Excel
      try {
        const ruta = rutas.find(
          (r) =>
            r.nombre.trim().toLowerCase() === fila.ruta.trim().toLowerCase(),
        );
        if (!ruta) throw new ErrorFila(`No existe la ruta "${fila.ruta}"`);
        const montos = this.validarMontos(fila);
        if (dto.simular) {
          resultados.push({ fila: numeroFila, estado: 'OK' });
          continue;
        }
        const numero = await this.prisma.$transaction((tx) =>
          this.importarFila(fila, ruta.id, montos, usuario, tx),
        );
        resultados.push({
          fila: numeroFila,
          estado: 'OK',
          creditoNumero: numero,
        });
      } catch (e) {
        resultados.push({
          fila: numeroFila,
          estado: 'ERROR',
          error: (e as Error).message,
        });
      }
    }

    if (!dto.simular) await this.ajustarNumeracion();
    return {
      total: resultados.length,
      correctas: resultados.filter((r) => r.estado === 'OK').length,
      errores: resultados.filter((r) => r.estado === 'ERROR'),
      resultados,
    };
  }

  /**
   * Una cartilla digitada a mano: crea el crédito con todos sus pagos en una sola
   * transacción. El saldo sale de los pagos (puede quedar cancelado).
   */
  async digitarCartilla(dto: DigitarCartillaDto, usuario: UsuarioSesion) {
    const ruta = await this.prisma.ruta.findFirst({
      where: { nombre: { equals: dto.ruta.trim(), mode: 'insensitive' } },
    });
    if (!ruta) throw new BadRequestException(`No existe la ruta "${dto.ruta}"`);
    const cuota = aCentavos(dto.cuotaMensual);
    const entrada = aCentavos(dto.entrada ?? '0');
    const financiado = cuota * dto.plazo;
    const pagado = dto.pagos.reduce((s, p) => s + aCentavos(p.monto), 0);
    if (cuota <= 0)
      throw new BadRequestException('La cuota mensual debe ser mayor a 0');
    if (pagado > financiado)
      throw new BadRequestException(
        `Los pagos suman ${aDecimal(pagado)}, más que plazo × cuota (${aDecimal(financiado)})`,
      );

    try {
      const credito = await this.prisma.$transaction(
        async (tx) => {
          const credito = await this.crearCredito(
            dto,
            ruta.id,
            { cuota, entrada, financiado },
            usuario,
            tx,
          );
          const cliente = await tx.cliente.findUniqueOrThrow({
            where: { id: credito.clienteId },
          });
          const pagos = prepararPagos(
            credito.numero,
            dto.fechaCredito.slice(0, 10),
            cliente.cedula,
            dto.pagos.map((p, i) => ({ ...p, fila: i + 1 })),
          );
          await this.historial.registrarPagos(credito.id, pagos, usuario, tx);
          return this.creditos.recalcular(credito.id, tx);
        },
        { timeout: 60_000 },
      );
      if (dto.numeroCredito) await this.ajustarNumeracion();
      return {
        id: credito.id,
        numero: credito.numero,
        saldo: credito.saldo.toFixed(2),
        estado: credito.estado,
      };
    } catch (e) {
      if (e instanceof ErrorFila || e instanceof ErrorCredito)
        throw new BadRequestException(
          e.message.replace(/^Fila (\d+):/, 'Pago $1:'),
        );
      throw e;
    }
  }

  /** Si se usaron números de las cartillas, el siguiente crédito nuevo continúa después del mayor. */
  private async ajustarNumeracion() {
    await this.prisma
      .$executeRaw`SELECT setval(pg_get_serial_sequence('credito', 'numero'), GREATEST((SELECT MAX(numero) FROM credito), 1))`;
  }

  private validarMontos(fila: FilaImportacionDto) {
    const cuota = aCentavos(fila.cuotaMensual);
    const entrada = aCentavos(fila.entrada ?? '0');
    const saldo = aCentavos(fila.saldoActual);
    const financiado = cuota * fila.plazo;
    if (cuota <= 0) throw new ErrorFila('La cuota mensual debe ser mayor a 0');
    if (saldo <= 0)
      throw new ErrorFila(
        'El saldo actual debe ser mayor a 0 (los créditos cancelados no se importan)',
      );
    if (saldo > financiado) {
      throw new ErrorFila(
        `El saldo ${aDecimal(saldo)} es mayor que plazo × cuota (${aDecimal(financiado)})`,
      );
    }
    return { cuota, entrada, saldo, financiado };
  }

  private async importarFila(
    fila: FilaImportacionDto,
    rutaId: string,
    m: ReturnType<ImportacionService['validarMontos']>,
    usuario: UsuarioSesion,
    tx: Parameters<CreditosService['crearEnTx']>[2],
  ) {
    const credito = await this.crearCredito(fila, rutaId, m, usuario, tx);
    const pagado = m.financiado - m.saldo;
    if (pagado > 0) {
      await this.abonos.registrarEnTx(
        {
          id: randomUUID(),
          creditoId: credito.id,
          monto: aDecimal(pagado),
          fechaHora: new Date(
            `${fila.fechaCredito.slice(0, 10)}T17:00:00Z`,
          ).toISOString(),
          numeroRecibo: `MIG-${credito.numero}`,
          observacion: 'Pagos anteriores según cartilla de papel',
        },
        usuario,
        tx,
      );
    } else {
      await this.creditos.recalcular(credito.id, tx);
    }
    return credito.numero;
  }

  /** Sector, cliente y artículo (se crean si faltan) y el crédito con sus cuotas. */
  private async crearCredito(
    fila: Omit<FilaImportacionDto, 'saldoActual'>,
    rutaId: string,
    m: { cuota: number; entrada: number; financiado: number },
    usuario: UsuarioSesion,
    tx: Parameters<CreditosService['crearEnTx']>[2],
  ) {
    const sector =
      (await tx.sector.findFirst({
        where: {
          rutaId,
          nombre: { equals: fila.sector.trim(), mode: 'insensitive' },
        },
      })) ??
      (await tx.sector.create({
        data: { rutaId, nombre: fila.sector.trim() },
      }));

    const cliente =
      (await tx.cliente.findUnique({
        where: { cedula: fila.cedula.trim() },
      })) ??
      (await tx.cliente.create({
        data: {
          cedula: fila.cedula.trim(),
          nombres: fila.nombres.trim(),
          apellidos: fila.apellidos.trim(),
          telefono: fila.telefono,
          direccion: fila.direccion,
          referencia: fila.referencia,
          sectorId: sector.id,
        },
      }));

    const articulo =
      (await tx.articulo.findFirst({
        where: {
          descripcion: { equals: fila.articulo.trim(), mode: 'insensitive' },
          marca: fila.marca
            ? { equals: fila.marca.trim(), mode: 'insensitive' }
            : null,
          modelo: fila.modelo
            ? { equals: fila.modelo.trim(), mode: 'insensitive' }
            : null,
        },
      })) ??
      (await tx.articulo.create({
        data: {
          descripcion: fila.articulo.trim(),
          marca: fila.marca?.trim(),
          modelo: fila.modelo?.trim(),
        },
      }));

    if (
      fila.numeroCredito &&
      (await tx.credito.findUnique({ where: { numero: fila.numeroCredito } }))
    ) {
      throw new ErrorFila(`Ya existe el crédito número ${fila.numeroCredito}`);
    }

    return this.creditos.crearEnTx(
      {
        clienteId: cliente.id,
        fechaCredito: fila.fechaCredito,
        plazo: fila.plazo,
        valorCuotaMensual: aDecimal(m.cuota),
        entrada: aDecimal(m.entrada),
        frecuencia: fila.frecuencia,
        observacion: 'Importado desde cartilla de papel',
        detalles: [
          {
            articuloId: articulo.id,
            serie: fila.serie,
            precio: aDecimal(m.entrada + m.financiado),
          },
        ],
      },
      usuario,
      tx,
      fila.numeroCredito,
    );
  }
}
