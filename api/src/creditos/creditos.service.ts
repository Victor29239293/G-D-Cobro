import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { ambitoCreditos } from '../comun/ambito.js';
import { AuditoriaService } from '../comun/auditoria.service.js';
import { paginar } from '../comun/paginacion.js';
import {
  estadoCuota,
  faltaParaEstarAlDia,
  generarCuotas,
  valorPorVisita,
} from '../dominio/credito.js';
import { aCentavos, aDecimal } from '../dominio/dinero.js';
import { hoyEnEcuador } from '../dominio/fechas.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  BuscarCreditosDto,
  CambiarFrecuenciaDto,
  CrearCreditoDto,
} from './creditos.dto.js';

type Tx = Prisma.TransactionClient;

@Injectable()
export class CreditosService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly auditoria: AuditoriaService,
  ) {}

  crear(dto: CrearCreditoDto, usuario: UsuarioSesion) {
    return this.prisma.$transaction((tx) => this.crearEnTx(dto, usuario, tx));
  }

  /** Crea el crédito con sus cuotas dentro de una transacción existente. `numero` sirve para la carga inicial. */
  async crearEnTx(
    dto: CrearCreditoDto,
    usuario: UsuarioSesion,
    tx: Tx,
    numero?: number,
  ) {
    const cuota = aCentavos(dto.valorCuotaMensual);
    const entrada = aCentavos(dto.entrada ?? '0');
    const financiado = cuota * dto.plazo;
    const total = entrada + financiado;
    const sumaArticulos = dto.detalles.reduce(
      (s, d) => s + aCentavos(d.precio),
      0,
    );
    if (sumaArticulos !== total) {
      throw new BadRequestException(
        `Los precios de los artículos suman ${aDecimal(sumaArticulos)}, pero entrada + plazo × cuota da ${aDecimal(total)}`,
      );
    }
    const cuotas = generarCuotas(new Date(dto.fechaCredito), dto.plazo, cuota);

    const credito = await tx.credito.create({
      data: {
        numero,
        clienteId: dto.clienteId,
        fechaCredito: new Date(dto.fechaCredito),
        plazo: dto.plazo,
        valorCuotaMensual: aDecimal(cuota),
        entrada: aDecimal(entrada),
        montoTotal: aDecimal(total),
        saldo: aDecimal(financiado),
        frecuencia: dto.frecuencia,
        cobradorId: dto.cobradorId,
        observacion: dto.observacion,
        creadoPorId: usuario.sub,
        detalles: {
          create: dto.detalles.map((d) => ({
            articuloId: d.articuloId,
            serie: d.serie,
            precio: d.precio,
          })),
        },
        cuotas: {
          create: cuotas.map((c) => ({
            numero: c.numero,
            fechaVencimiento: c.fechaVencimiento,
            valor: aDecimal(c.valor),
          })),
        },
      },
    });
    await this.auditoria.registrar(
      {
        usuarioId: usuario.sub,
        entidad: 'credito',
        entidadId: credito.id,
        accion: 'crear',
        datos: dto,
      },
      tx,
    );
    return credito;
  }

  async buscar(f: BuscarCreditosDto, usuario: UsuarioSesion) {
    const where: Prisma.CreditoWhereInput = {
      AND: [
        ambitoCreditos(usuario),
        f.estado ? { estado: f.estado } : {},
        f.clienteId ? { clienteId: f.clienteId } : {},
        f.rutaId ? { cliente: { sector: { rutaId: f.rutaId } } } : {},
        f.q
          ? {
              OR: [
                ...(/^\d+$/.test(f.q) && f.q.length < 9
                  ? [{ numero: Number(f.q) }]
                  : []),
                { cliente: { cedula: { startsWith: f.q } } },
                {
                  cliente: {
                    apellidos: { contains: f.q, mode: 'insensitive' },
                  },
                },
                {
                  cliente: { nombres: { contains: f.q, mode: 'insensitive' } },
                },
              ],
            }
          : {},
      ],
    };
    const [total, datos] = await this.prisma.$transaction([
      this.prisma.credito.count({ where }),
      this.prisma.credito.findMany({
        where,
        include: {
          cliente: {
            select: { id: true, cedula: true, nombres: true, apellidos: true },
          },
        },
        orderBy: { numero: 'desc' },
        ...paginar(f),
      }),
    ]);
    return { total, datos };
  }

  /** Cartilla digital: todo lo que tenía la cartilla de papel, más lo calculado. */
  async cartilla(id: string, usuario: UsuarioSesion) {
    const credito = await this.prisma.credito.findFirst({
      where: { id, ...ambitoCreditos(usuario) },
      include: {
        cliente: { include: { sector: { include: { ruta: true } } } },
        cobrador: { include: { usuario: { select: { nombre: true } } } },
        detalles: { include: { articulo: true } },
        cuotas: { orderBy: { numero: 'asc' } },
        abonos: {
          orderBy: { fechaHora: 'asc' },
          include: { aplicaciones: true },
        },
        visitas: { orderBy: { fechaHora: 'desc' }, take: 50 },
      },
    });
    if (!credito) throw new NotFoundException('Crédito no encontrado');
    const hoy = hoyEnEcuador();
    const cuotas = credito.cuotas.map((c) => ({
      fechaVencimiento: c.fechaVencimiento,
      valor: aCentavos(c.valor),
      valorPagado: aCentavos(c.valorPagado),
    }));
    const { atrasado, faltaMesActual } = faltaParaEstarAlDia(cuotas, hoy);
    return {
      ...credito,
      resumen: {
        valorPorVisita: aDecimal(
          valorPorVisita(
            aCentavos(credito.valorCuotaMensual),
            credito.frecuencia,
          ),
        ),
        atrasado: aDecimal(atrasado),
        faltaMesActual: aDecimal(faltaMesActual),
        cuotasPagadas: credito.cuotas.filter((c) => c.estado === 'PAGADA')
          .length,
      },
    };
  }

  async cambiarFrecuencia(
    id: string,
    dto: CambiarFrecuenciaDto,
    usuario: UsuarioSesion,
  ) {
    const credito = await this.prisma.credito.update({
      where: { id },
      data: { frecuencia: dto.frecuencia },
    });
    await this.auditoria.registrar({
      usuarioId: usuario.sub,
      entidad: 'credito',
      entidadId: id,
      accion: 'cambiar_frecuencia',
      datos: dto,
    });
    return credito;
  }

  /** Recalcula estado de cuotas, saldo y estado del crédito. Úsese dentro de la transacción del abono. */
  async recalcular(creditoId: string, tx: Tx) {
    const credito = await tx.credito.findUniqueOrThrow({
      where: { id: creditoId },
      include: { cuotas: true },
    });
    if (credito.estado === 'ANULADO') return credito;
    const hoy = hoyEnEcuador();
    let saldo = 0;
    let atrasado = false;
    for (const c of credito.cuotas) {
      const valores = {
        fechaVencimiento: c.fechaVencimiento,
        valor: aCentavos(c.valor),
        valorPagado: aCentavos(c.valorPagado),
      };
      const estado = estadoCuota(valores, hoy);
      saldo += Math.max(0, valores.valor - valores.valorPagado);
      if (estado === 'VENCIDA') atrasado = true;
      if (estado !== c.estado)
        await tx.cuota.update({ where: { id: c.id }, data: { estado } });
    }
    const estado = saldo === 0 ? 'CANCELADO' : atrasado ? 'EN_MORA' : 'VIGENTE';
    return tx.credito.update({
      where: { id: creditoId },
      data: { saldo: aDecimal(saldo), estado },
    });
  }

  /** Marca la mora de todos los créditos abiertos (para ejecutar a diario). */
  async recalcularTodos() {
    const abiertos = await this.prisma.credito.findMany({
      where: { estado: { in: ['VIGENTE', 'EN_MORA'] } },
      select: { id: true },
    });
    for (const { id } of abiertos) {
      await this.prisma.$transaction((tx) => this.recalcular(id, tx));
    }
    return { recalculados: abiertos.length };
  }
}
