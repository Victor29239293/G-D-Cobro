import { Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import { AbonosService } from '../abonos/abonos.service.js';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { CreditosService } from '../creditos/creditos.service.js';
import { aCentavos, aDecimal } from '../dominio/dinero.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { FilaImportacionDto, ImportarCreditosDto } from './importacion.dto.js';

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

    if (!dto.simular) {
      // Si se usaron números de las cartillas, el siguiente crédito nuevo continúa después del mayor.
      await this.prisma
        .$executeRaw`SELECT setval(pg_get_serial_sequence('credito', 'numero'), GREATEST((SELECT MAX(numero) FROM credito), 1))`;
    }
    return {
      total: resultados.length,
      correctas: resultados.filter((r) => r.estado === 'OK').length,
      errores: resultados.filter((r) => r.estado === 'ERROR'),
      resultados,
    };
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

    const credito = await this.creditos.crearEnTx(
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
}
