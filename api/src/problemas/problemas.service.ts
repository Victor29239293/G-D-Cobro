import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { ambitoClientes } from '../comun/ambito.js';
import { AuditoriaService } from '../comun/auditoria.service.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  BuscarProblemasDto,
  CambiarEstadoProblemaDto,
  ReportarProblemaDto,
} from './problemas.dto.js';

/** Los resueltos se siguen bajando al teléfono unos días, para que el cobrador vea la respuesta. */
const DIAS_RESUELTOS_EN_TELEFONO = 30;

const incluirLista = {
  cliente: {
    select: {
      id: true,
      nombres: true,
      apellidos: true,
      cedula: true,
      telefono: true,
      direccion: true,
      referencia: true,
      latitud: true,
      longitud: true,
      sector: {
        select: { nombre: true, ruta: { select: { id: true, nombre: true } } },
      },
    },
  },
  credito: {
    select: { id: true, numero: true, saldo: true, estado: true },
  },
  cobrador: { select: { usuario: { select: { nombre: true } } } },
  atendidoPor: { select: { nombre: true } },
} satisfies Prisma.ProblemaInclude;

@Injectable()
export class ProblemasService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly auditoria: AuditoriaService,
  ) {}

  /** Lo reporta el cobrador desde el teléfono (vía sincronización). Idempotente por id. */
  async reportar(dto: ReportarProblemaDto, usuario: UsuarioSesion) {
    if (!usuario.cobradorId)
      throw new ForbiddenException('Solo un cobrador reporta problemas');
    const existente = await this.prisma.problema.findUnique({
      where: { id: dto.id },
    });
    if (existente) return { estado: 'DUPLICADO' as const, registro: existente };
    const cliente = await this.prisma.cliente.findFirst({
      where: { id: dto.clienteId, ...ambitoClientes(usuario) },
      select: { id: true },
    });
    if (!cliente)
      throw new NotFoundException('Cliente no encontrado o fuera de su ruta');
    if (dto.creditoId) {
      const credito = await this.prisma.credito.findFirst({
        where: { id: dto.creditoId, clienteId: dto.clienteId },
        select: { id: true },
      });
      if (!credito)
        throw new BadRequestException('El crédito no es de este cliente');
    }
    const problema = await this.prisma.problema.create({
      data: {
        ...dto,
        cobradorId: usuario.cobradorId,
        fechaHora: new Date(dto.fechaHora),
      },
    });
    return { estado: 'APLICADO' as const, registro: problema };
  }

  /** Bandeja del supervisor: los más recientes primero. */
  listar(f: BuscarProblemasDto) {
    return this.prisma.problema.findMany({
      where: {
        estado: f.estado,
        ...(f.rutaId ? { cliente: { sector: { rutaId: f.rutaId } } } : {}),
      },
      include: incluirLista,
      orderBy: { fechaHora: 'desc' },
      take: 300,
    });
  }

  /** Detalle con lo necesario para atenderlo en el sitio: cuotas y últimos abonos del crédito. */
  async detalle(id: string) {
    const problema = await this.prisma.problema.findUnique({
      where: { id },
      include: {
        ...incluirLista,
        credito: {
          include: {
            cuotas: { orderBy: { numero: 'asc' } },
            detalles: { include: { articulo: true } },
            abonos: {
              where: { estado: 'REGISTRADO' },
              orderBy: { fechaHora: 'desc' },
              take: 10,
            },
          },
        },
      },
    });
    if (!problema) throw new NotFoundException('Problema no encontrado');
    return problema;
  }

  async cambiarEstado(
    id: string,
    dto: CambiarEstadoProblemaDto,
    usuario: UsuarioSesion,
  ) {
    const actual = await this.prisma.problema.findUnique({ where: { id } });
    if (!actual) throw new NotFoundException('Problema no encontrado');
    const resuelto = dto.estado === 'RESUELTO';
    return this.prisma.$transaction(async (tx) => {
      const problema = await tx.problema.update({
        where: { id },
        data: {
          estado: dto.estado,
          atendidoPorId: usuario.sub,
          // Al reabrirlo se borra la resolución anterior.
          resolucion: resuelto ? dto.resolucion : null,
          resueltoEn: resuelto ? new Date() : null,
        },
        include: incluirLista,
      });
      await this.auditoria.registrar(
        {
          usuarioId: usuario.sub,
          entidad: 'problema',
          entidadId: id,
          accion: `estado:${dto.estado}`,
          datos: { anterior: actual.estado, resolucion: dto.resolucion },
        },
        tx,
      );
      return problema;
    });
  }

  /** Para la bajada del cobrador: los de su ruta sin resolver o resueltos hace poco. */
  paraRuta(usuario: UsuarioSesion, desde?: Date) {
    const limite = new Date(
      Date.now() - DIAS_RESUELTOS_EN_TELEFONO * 24 * 60 * 60 * 1000,
    );
    return this.prisma.problema.findMany({
      where: {
        cliente: ambitoClientes(usuario),
        ...(desde
          ? { actualizadoEn: { gt: desde } }
          : {
              OR: [
                { estado: { not: 'RESUELTO' } },
                { resueltoEn: { gte: limite } },
              ],
            }),
      },
      orderBy: { fechaHora: 'asc' },
    });
  }
}
