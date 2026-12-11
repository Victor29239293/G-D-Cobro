import { BadRequestException, Injectable } from '@nestjs/common';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { AuditoriaService } from '../comun/auditoria.service.js';
import { aCentavos, aDecimal } from '../dominio/dinero.js';
import { rangoDiaEcuador } from '../dominio/fechas.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { RegistrarEntregaDto } from './caja.dto.js';

@Injectable()
export class CajaService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly auditoria: AuditoriaService,
  ) {}

  /**
   * Cuadre del día: por cobrador, lo cobrado en efectivo y transferencia,
   * la entrega registrada y los créditos cobrados por más de un cobrador ese día.
   */
  async cuadre(fecha: string) {
    const rango = rangoDiaEcuador(fecha);
    const [cobradores, abonos, entregas] = await Promise.all([
      this.prisma.cobrador.findMany({
        where: { usuario: { estado: 'ACTIVO' } },
        include: {
          usuario: { select: { nombre: true } },
          ruta: { select: { nombre: true } },
        },
        orderBy: { prefijoRecibo: 'asc' },
      }),
      this.prisma.abono.findMany({
        where: { estado: 'REGISTRADO', fechaHora: rango },
        include: {
          credito: {
            select: {
              numero: true,
              cliente: { select: { nombres: true, apellidos: true } },
            },
          },
        },
        orderBy: { fechaHora: 'asc' },
      }),
      this.prisma.entregaCaja.findMany({
        where: { fecha: new Date(`${fecha.slice(0, 10)}T00:00:00Z`) },
        include: { recibidoPor: { select: { nombre: true } } },
      }),
    ]);

    const porCredito = new Map<string, Set<string>>();
    for (const a of abonos) {
      const set = porCredito.get(a.creditoId) ?? new Set<string>();
      set.add(a.cobradorId ?? 'oficina');
      porCredito.set(a.creditoId, set);
    }
    const repetidos = [...porCredito.entries()]
      .filter(([, s]) => s.size > 1)
      .map(([id]) => id);

    const totales = (lista: typeof abonos) => ({
      cantidadAbonos: lista.length,
      totalEfectivo: aDecimal(
        lista
          .filter((a) => a.formaPago === 'EFECTIVO')
          .reduce((s, a) => s + aCentavos(a.monto), 0),
      ),
      totalTransferencia: aDecimal(
        lista
          .filter((a) => a.formaPago === 'TRANSFERENCIA')
          .reduce((s, a) => s + aCentavos(a.monto), 0),
      ),
    });

    const filas = cobradores.map((c) => {
      const propios = abonos.filter((a) => a.cobradorId === c.id);
      return {
        cobrador: {
          id: c.id,
          nombre: c.usuario.nombre,
          prefijoRecibo: c.prefijoRecibo,
          ruta: c.ruta?.nombre ?? null,
        },
        ...totales(propios),
        entrega: entregas.find((e) => e.cobradorId === c.id) ?? null,
        abonos: propios,
      };
    });
    // Pagos registrados en oficina (sin cobrador): no entran en la caja de nadie.
    const deOficina = abonos.filter((a) => a.cobradorId === null);
    return {
      fecha: fecha.slice(0, 10),
      filas,
      oficina: { ...totales(deOficina), abonos: deOficina },
      creditosConVariosCobradores: repetidos,
    };
  }

  /** Registra lo que el cobrador entregó; la diferencia se calcula contra el efectivo cobrado. */
  async registrarEntrega(dto: RegistrarEntregaDto, usuario: UsuarioSesion) {
    const fecha = dto.fecha.slice(0, 10);
    const rango = rangoDiaEcuador(fecha);
    const sumas = await this.prisma.abono.groupBy({
      by: ['formaPago'],
      where: {
        estado: 'REGISTRADO',
        cobradorId: dto.cobradorId,
        fechaHora: rango,
      },
      _sum: { monto: true },
    });
    const total = (forma: string) =>
      aCentavos(sumas.find((s) => s.formaPago === forma)?._sum.monto ?? '0');
    const efectivo = total('EFECTIVO');
    const entregado = aCentavos(dto.efectivoEntregado);
    const existente = await this.prisma.entregaCaja.findUnique({
      where: {
        cobradorId_fecha: {
          cobradorId: dto.cobradorId,
          fecha: new Date(`${fecha}T00:00:00Z`),
        },
      },
    });
    if (existente)
      throw new BadRequestException(
        'Ya se registró la entrega de ese cobrador para ese día',
      );

    const entrega = await this.prisma.entregaCaja.create({
      data: {
        cobradorId: dto.cobradorId,
        fecha: new Date(`${fecha}T00:00:00Z`),
        totalEfectivo: aDecimal(efectivo),
        totalTransferencia: aDecimal(total('TRANSFERENCIA')),
        efectivoEntregado: aDecimal(entregado),
        diferencia: aDecimal(entregado - efectivo),
        observacion: dto.observacion,
        recibidoPorId: usuario.sub,
      },
    });
    await this.auditoria.registrar({
      usuarioId: usuario.sub,
      entidad: 'entrega_caja',
      entidadId: entrega.id,
      accion: 'registrar',
      datos: dto,
    });
    return entrega;
  }
}
