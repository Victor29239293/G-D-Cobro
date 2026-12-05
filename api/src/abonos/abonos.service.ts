import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { ambitoClientes, ambitoCreditos } from '../comun/ambito.js';
import { AuditoriaService } from '../comun/auditoria.service.js';
import { CreditosService } from '../creditos/creditos.service.js';
import { aplicarAbono } from '../dominio/credito.js';
import { aCentavos, aDecimal } from '../dominio/dinero.js';
import { rangoDiaEcuador } from '../dominio/fechas.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  BuscarAbonosDto,
  RegistrarAbonoDto,
  RegistrarVisitaDto,
} from './abonos.dto.js';

export type ResultadoRegistro<T> = {
  estado: 'APLICADO' | 'DUPLICADO';
  registro: T;
};

@Injectable()
export class AbonosService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly creditos: CreditosService,
    private readonly auditoria: AuditoriaService,
  ) {}

  /**
   * Registra un abono una sola vez por su UUID (idempotente) y lo reparte
   * entre las cuotas más antiguas primero.
   */
  async registrar(
    dto: RegistrarAbonoDto,
    usuario: UsuarioSesion,
  ): Promise<ResultadoRegistro<unknown>> {
    const existente = await this.prisma.abono.findUnique({
      where: { id: dto.id },
    });
    if (existente) {
      if (
        existente.creditoId !== dto.creditoId ||
        aCentavos(existente.monto) !== aCentavos(dto.monto)
      ) {
        throw new ConflictException(
          'Ya existe un abono con ese id y datos distintos',
        );
      }
      return { estado: 'DUPLICADO', registro: existente };
    }
    if (usuario.rol === 'COBRADOR' && !dto.numeroRecibo) {
      throw new BadRequestException(
        'El cobrador debe enviar el número de recibo',
      );
    }
    const abono = await this.prisma.$transaction((tx) =>
      this.registrarEnTx(dto, usuario, tx),
    );
    return { estado: 'APLICADO', registro: abono };
  }

  /** Aplica un abono nuevo dentro de una transacción existente (sin control de duplicado). */
  async registrarEnTx(
    dto: RegistrarAbonoDto,
    usuario: UsuarioSesion,
    tx: Prisma.TransactionClient,
  ) {
    const monto = aCentavos(dto.monto);
    // Bloquea el crédito para que dos abonos simultáneos no se pisen.
    await tx.$queryRaw`SELECT id FROM credito WHERE id = ${dto.creditoId}::uuid FOR UPDATE`;
    const credito = await tx.credito.findFirst({
      where: { id: dto.creditoId, ...ambitoCreditos(usuario) },
      include: { cuotas: true },
    });
    if (!credito)
      throw new NotFoundException('Crédito no encontrado o fuera de su ruta');
    if (credito.estado === 'ANULADO' || credito.estado === 'CANCELADO') {
      throw new BadRequestException(
        `El crédito está ${credito.estado.toLowerCase()}`,
      );
    }

    const correlativo = await this.validarRecibo(dto.numeroRecibo, usuario, tx);

    let aplicaciones;
    try {
      aplicaciones = aplicarAbono(
        credito.cuotas.map((c) => ({
          id: c.id,
          numero: c.numero,
          fechaVencimiento: c.fechaVencimiento,
          valor: aCentavos(c.valor),
          valorPagado: aCentavos(c.valorPagado),
        })),
        monto,
      );
    } catch (e) {
      throw new BadRequestException((e as Error).message);
    }

    const creado = await tx.abono.create({
      data: {
        id: dto.id,
        creditoId: dto.creditoId,
        cobradorId: usuario.cobradorId ?? null, // en oficina no cuenta en la caja de un cobrador
        fechaHora: new Date(dto.fechaHora),
        monto: aDecimal(monto),
        formaPago: dto.formaPago,
        numeroRecibo:
          dto.numeroRecibo ?? `OF-${randomUUID().slice(0, 8).toUpperCase()}`,
        latitud: dto.latitud,
        longitud: dto.longitud,
        observacion: dto.observacion,
        aplicaciones: {
          create: aplicaciones.map((a) => ({
            cuotaId: a.cuotaId,
            monto: aDecimal(a.monto),
          })),
        },
      },
      include: { aplicaciones: true },
    });
    for (const a of aplicaciones) {
      await tx.cuota.update({
        where: { id: a.cuotaId },
        data: { valorPagado: { increment: aDecimal(a.monto) } },
      });
    }
    if (correlativo) {
      await tx.cobrador.updateMany({
        where: { id: usuario.cobradorId, ultimoRecibo: { lt: correlativo } },
        data: { ultimoRecibo: correlativo },
      });
    }
    await this.creditos.recalcular(dto.creditoId, tx);
    await this.auditoria.registrar(
      {
        usuarioId: usuario.sub,
        entidad: 'abono',
        entidadId: creado.id,
        accion: 'registrar',
        datos: dto,
      },
      tx,
    );
    return creado;
  }

  /** Solo la secretaría o el administrador anulan; el abono nunca se borra. */
  async anular(id: string, motivo: string, usuario: UsuarioSesion) {
    return this.prisma.$transaction(async (tx) => {
      const abono = await tx.abono.findUnique({
        where: { id },
        include: { aplicaciones: true },
      });
      if (!abono) throw new NotFoundException('Abono no encontrado');
      if (abono.estado === 'ANULADO')
        throw new BadRequestException('El abono ya está anulado');
      await tx.$queryRaw`SELECT id FROM credito WHERE id = ${abono.creditoId}::uuid FOR UPDATE`;
      for (const a of abono.aplicaciones) {
        await tx.cuota.update({
          where: { id: a.cuotaId },
          data: { valorPagado: { decrement: a.monto } },
        });
      }
      const anulado = await tx.abono.update({
        where: { id },
        data: {
          estado: 'ANULADO',
          anuladoPorId: usuario.sub,
          anuladoEn: new Date(),
          motivoAnulacion: motivo,
        },
      });
      // Un crédito cancelado vuelve a abrirse si se anula un abono.
      await tx.credito.updateMany({
        where: { id: abono.creditoId, estado: 'CANCELADO' },
        data: { estado: 'VIGENTE' },
      });
      await this.creditos.recalcular(abono.creditoId, tx);
      await this.auditoria.registrar(
        {
          usuarioId: usuario.sub,
          entidad: 'abono',
          entidadId: id,
          accion: 'anular',
          datos: { motivo },
        },
        tx,
      );
      return anulado;
    });
  }

  listar(f: BuscarAbonosDto, usuario: UsuarioSesion) {
    const cobradorId =
      usuario.rol === 'COBRADOR' ? usuario.cobradorId : f.cobradorId;
    return this.prisma.abono.findMany({
      where: {
        cobradorId,
        creditoId: f.creditoId,
        fechaHora: f.fecha ? rangoDiaEcuador(f.fecha) : undefined,
      },
      include: {
        credito: {
          select: {
            numero: true,
            cliente: {
              select: { nombres: true, apellidos: true, cedula: true },
            },
          },
        },
        cobrador: {
          select: {
            prefijoRecibo: true,
            usuario: { select: { nombre: true } },
          },
        },
      },
      orderBy: { fechaHora: 'asc' },
      take: 1000,
    });
  }

  /** Base del cuadre de caja: lo cobrado por cada cobrador en un día. */
  async resumenDia(fecha: string, usuario: UsuarioSesion) {
    const grupos = await this.prisma.abono.groupBy({
      by: ['cobradorId', 'formaPago'],
      where: {
        estado: 'REGISTRADO',
        fechaHora: rangoDiaEcuador(fecha),
        ...(usuario.rol === 'COBRADOR'
          ? { cobradorId: usuario.cobradorId }
          : {}),
      },
      _sum: { monto: true },
      _count: { _all: true },
    });
    return grupos.map((g) => ({
      cobradorId: g.cobradorId,
      formaPago: g.formaPago,
      total: g._sum.monto?.toFixed(2) ?? '0.00',
      cantidad: g._count._all,
    }));
  }

  async registrarVisita(
    dto: RegistrarVisitaDto,
    usuario: UsuarioSesion,
  ): Promise<ResultadoRegistro<unknown>> {
    if (!usuario.cobradorId)
      throw new ForbiddenException('Solo un cobrador registra visitas');
    const existente = await this.prisma.visita.findUnique({
      where: { id: dto.id },
    });
    if (existente) return { estado: 'DUPLICADO', registro: existente };
    const cliente = await this.prisma.cliente.findFirst({
      where: { id: dto.clienteId, ...ambitoClientes(usuario) },
    });
    if (!cliente)
      throw new NotFoundException('Cliente no encontrado o fuera de su ruta');
    const visita = await this.prisma.visita.create({
      data: {
        ...dto,
        cobradorId: usuario.cobradorId,
        fechaHora: new Date(dto.fechaHora),
        fechaPromesa: dto.fechaPromesa ? new Date(dto.fechaPromesa) : undefined,
      },
    });
    return { estado: 'APLICADO', registro: visita };
  }

  /** El recibo del cobrador debe ser "<prefijo>-<correlativo>"; devuelve el correlativo. */
  private async validarRecibo(
    numeroRecibo: string | undefined,
    usuario: UsuarioSesion,
    tx: Prisma.TransactionClient,
  ) {
    if (!usuario.cobradorId || !numeroRecibo) return null;
    const cobrador = await tx.cobrador.findUniqueOrThrow({
      where: { id: usuario.cobradorId },
    });
    const coincide = new RegExp(`^${cobrador.prefijoRecibo}-(\\d{1,9})$`).exec(
      numeroRecibo,
    );
    if (!coincide) {
      throw new BadRequestException(
        `El recibo debe tener el formato ${cobrador.prefijoRecibo}-<número>`,
      );
    }
    return Number(coincide[1]);
  }
}
