import { Injectable, NotFoundException } from '@nestjs/common';
import type { UsuarioSesion } from '../auth/decoradores.js';
import { ambitoClientes } from '../comun/ambito.js';
import { paginar } from '../comun/paginacion.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  ActualizarClienteDto,
  BuscarClientesDto,
  CrearClienteDto,
} from './clientes.dto.js';

@Injectable()
export class ClientesService {
  constructor(private readonly prisma: PrismaService) {}

  async buscar(f: BuscarClientesDto, usuario: UsuarioSesion) {
    const where: Prisma.ClienteWhereInput = {
      AND: [
        ambitoClientes(usuario),
        f.sectorId ? { sectorId: f.sectorId } : {},
        f.rutaId ? { sector: { rutaId: f.rutaId } } : {},
        f.q
          ? {
              OR: [
                { cedula: { startsWith: f.q } },
                { nombres: { contains: f.q, mode: 'insensitive' } },
                { apellidos: { contains: f.q, mode: 'insensitive' } },
              ],
            }
          : {},
      ],
    };
    const [total, datos] = await this.prisma.$transaction([
      this.prisma.cliente.count({ where }),
      this.prisma.cliente.findMany({
        where,
        include: {
          sector: { include: { ruta: { select: { id: true, nombre: true } } } },
        },
        orderBy: [{ apellidos: 'asc' }, { nombres: 'asc' }],
        ...paginar(f),
      }),
    ]);
    return { total, datos };
  }

  async obtener(id: string, usuario: UsuarioSesion) {
    const cliente = await this.prisma.cliente.findFirst({
      where: { id, ...ambitoClientes(usuario) },
      include: {
        sector: { include: { ruta: true } },
        creditos: { orderBy: { fechaCredito: 'desc' } },
      },
    });
    if (!cliente) throw new NotFoundException('Cliente no encontrado');
    return cliente;
  }

  crear(dto: CrearClienteDto) {
    return this.prisma.cliente.create({ data: dto });
  }

  actualizar(id: string, dto: ActualizarClienteDto) {
    return this.prisma.cliente.update({ where: { id }, data: dto });
  }
}
