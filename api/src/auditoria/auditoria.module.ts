import { Controller, Get, Module, Query } from '@nestjs/common';
import { IsOptional, IsString } from 'class-validator';
import { Roles } from '../auth/decoradores.js';
import { PrismaService } from '../prisma/prisma.service.js';

class BuscarAuditoriaDto {
  @IsOptional() @IsString() entidad?: string;
  @IsOptional() @IsString() entidadId?: string;
}

@Controller()
export class ConsultasController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('auditoria')
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  async auditoria(@Query() q: BuscarAuditoriaDto) {
    const filas = await this.prisma.auditoria.findMany({
      where: { entidad: q.entidad, entidadId: q.entidadId },
      include: { usuario: { select: { nombre: true } } },
      orderBy: { fecha: 'desc' },
      take: 200,
    });
    return filas.map((f) => ({ ...f, id: f.id.toString() }));
  }

  @Get('cobradores')
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  cobradores() {
    return this.prisma.cobrador.findMany({
      include: {
        usuario: { select: { nombre: true, estado: true } },
        ruta: { select: { id: true, nombre: true } },
      },
      orderBy: { prefijoRecibo: 'asc' },
    });
  }
}

@Module({ controllers: [ConsultasController] })
export class ConsultasModule {}
