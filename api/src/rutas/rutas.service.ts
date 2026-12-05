import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  ActualizarRutaDto,
  ActualizarSectorDto,
  CrearRutaDto,
  CrearSectorDto,
} from './rutas.dto.js';

@Injectable()
export class RutasService {
  constructor(private readonly prisma: PrismaService) {}

  listar() {
    return this.prisma.ruta.findMany({
      orderBy: { nombre: 'asc' },
      include: {
        sectores: { orderBy: { orden: 'asc' } },
        cobradores: {
          include: { usuario: { select: { id: true, nombre: true } } },
        },
      },
    });
  }

  crear(dto: CrearRutaDto) {
    return this.prisma.ruta.create({ data: dto });
  }

  actualizar(id: string, dto: ActualizarRutaDto) {
    return this.prisma.ruta.update({ where: { id }, data: dto });
  }

  crearSector(dto: CrearSectorDto) {
    return this.prisma.sector.create({ data: dto });
  }

  actualizarSector(id: string, dto: ActualizarSectorDto) {
    return this.prisma.sector.update({ where: { id }, data: dto });
  }
}
