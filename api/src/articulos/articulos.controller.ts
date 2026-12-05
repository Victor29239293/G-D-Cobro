import {
  Body,
  Controller,
  Get,
  Injectable,
  Module,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { PartialType } from '@nestjs/mapped-types';
import { IsNumberString, IsOptional, IsString } from 'class-validator';
import { Roles } from '../auth/decoradores.js';
import { PrismaService } from '../prisma/prisma.service.js';

export class CrearArticuloDto {
  @IsString() descripcion: string;
  @IsOptional() @IsString() marca?: string;
  @IsOptional() @IsString() modelo?: string;
  @IsOptional() @IsNumberString() precioContado?: string;
  @IsOptional() @IsNumberString() precioCredito?: string;
}
export class ActualizarArticuloDto extends PartialType(CrearArticuloDto) {}

@Injectable()
export class ArticulosService {
  constructor(private readonly prisma: PrismaService) {}

  listar(q?: string) {
    return this.prisma.articulo.findMany({
      where: q
        ? {
            OR: [
              { descripcion: { contains: q, mode: 'insensitive' } },
              { marca: { contains: q, mode: 'insensitive' } },
              { modelo: { contains: q, mode: 'insensitive' } },
            ],
          }
        : {},
      orderBy: { descripcion: 'asc' },
      take: 100,
    });
  }

  crear(dto: CrearArticuloDto) {
    return this.prisma.articulo.create({ data: dto });
  }

  actualizar(id: string, dto: ActualizarArticuloDto) {
    return this.prisma.articulo.update({ where: { id }, data: dto });
  }
}

@Controller('articulos')
@Roles('ADMINISTRADOR', 'SECRETARIA')
export class ArticulosController {
  constructor(private readonly articulos: ArticulosService) {}

  @Get()
  listar(@Query('q') q?: string) {
    return this.articulos.listar(q);
  }

  @Post()
  crear(@Body() dto: CrearArticuloDto) {
    return this.articulos.crear(dto);
  }

  @Patch(':id')
  actualizar(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ActualizarArticuloDto,
  ) {
    return this.articulos.actualizar(id, dto);
  }
}

@Module({ controllers: [ArticulosController], providers: [ArticulosService] })
export class ArticulosModule {}
