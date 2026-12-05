import { Injectable, UnauthorizedException } from '@nestjs/common';
import { AbonosService } from '../abonos/abonos.service.js';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { ambitoClientes } from '../comun/ambito.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { SubidaDto } from './sync.dto.js';

const DIAS_HISTORIAL_ABONOS = 90;

type ResultadoItem = {
  id: string;
  estado: 'APLICADO' | 'DUPLICADO' | 'RECHAZADO';
  error?: string;
};

@Injectable()
export class SyncService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly abonos: AbonosService,
  ) {}

  /**
   * Bajada: datos de la ruta del cobrador. Con `desde`, solo lo que cambió.
   * `servidorHora` se guarda en el teléfono y se envía como `desde` la próxima vez.
   */
  async bajada(usuario: UsuarioSesion, desde?: string) {
    await this.verificarActivo(usuario);
    const servidorHora = new Date();
    const cambio = desde ? { actualizadoEn: { gt: new Date(desde) } } : {};
    const clientes = ambitoClientes(usuario);
    const desdeAbonos = new Date(
      Date.now() - DIAS_HISTORIAL_ABONOS * 24 * 60 * 60 * 1000,
    );

    const [cobrador, ruta, sectores, listaClientes, creditos, abonos] =
      await Promise.all([
        this.prisma.cobrador.findUnique({
          where: { id: usuario.cobradorId },
          select: { id: true, prefijoRecibo: true, ultimoRecibo: true },
        }),
        this.prisma.ruta.findUnique({
          where: { id: usuario.rutaId ?? undefined },
        }),
        this.prisma.sector.findMany({
          where: { rutaId: usuario.rutaId ?? undefined, ...cambio },
          orderBy: { orden: 'asc' },
        }),
        this.prisma.cliente.findMany({ where: { ...clientes, ...cambio } }),
        this.prisma.credito.findMany({
          where: {
            cliente: clientes,
            ...(desde ? cambio : { estado: { in: ['VIGENTE', 'EN_MORA'] } }),
          },
          include: {
            detalles: { include: { articulo: true } },
            cuotas: { orderBy: { numero: 'asc' } },
          },
        }),
        this.prisma.abono.findMany({
          where: {
            credito: { cliente: clientes },
            ...(desde
              ? cambio
              : { fechaHora: { gte: desdeAbonos }, estado: 'REGISTRADO' }),
          },
          orderBy: { fechaHora: 'asc' },
        }),
      ]);
    return {
      servidorHora: servidorHora.toISOString(),
      cobrador,
      ruta,
      sectores,
      clientes: listaClientes,
      creditos,
      abonos,
    };
  }

  /** Subida: procesa la cola del teléfono en orden; cada item es idempotente por su UUID. */
  async subida(dto: SubidaDto, usuario: UsuarioSesion) {
    await this.verificarActivo(usuario);
    const abonos: ResultadoItem[] = [];
    for (const abono of dto.abonos) {
      abonos.push(
        await this.procesar(abono.id, () =>
          this.abonos.registrar(abono, usuario),
        ),
      );
    }
    const visitas: ResultadoItem[] = [];
    for (const visita of dto.visitas) {
      visitas.push(
        await this.procesar(visita.id, () =>
          this.abonos.registrarVisita(visita, usuario),
        ),
      );
    }
    const ids = [...new Set(dto.abonos.map((a) => a.creditoId))];
    const creditos = await this.prisma.credito.findMany({
      where: { id: { in: ids } },
      include: { cuotas: { orderBy: { numero: 'asc' } } },
    });
    return {
      servidorHora: new Date().toISOString(),
      abonos,
      visitas,
      creditos,
    };
  }

  /** Un cobrador desactivado en la web deja de sincronizar aunque su token siga vigente. */
  private async verificarActivo(usuario: UsuarioSesion) {
    const u = await this.prisma.usuario.findUnique({
      where: { id: usuario.sub },
      select: { estado: true },
    });
    if (u?.estado !== 'ACTIVO')
      throw new UnauthorizedException('Usuario desactivado');
  }

  private async procesar(
    id: string,
    fn: () => Promise<{ estado: 'APLICADO' | 'DUPLICADO' }>,
  ): Promise<ResultadoItem> {
    try {
      const { estado } = await fn();
      return { id, estado };
    } catch (e) {
      return { id, estado: 'RECHAZADO', error: (e as Error).message };
    }
  }
}
