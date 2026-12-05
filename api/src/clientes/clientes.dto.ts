import { PartialType } from '@nestjs/mapped-types';
import {
  IsEnum,
  IsLatitude,
  IsLongitude,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
} from 'class-validator';
import { EstadoRegistro } from '../generated/prisma/enums.js';
import { PaginacionDto } from '../comun/paginacion.js';

export class CrearClienteDto {
  @Matches(/^\d{10}(\d{3})?$/, {
    message: 'La cédula debe tener 10 dígitos (o 13 si es RUC)',
  })
  cedula: string;
  @IsString() nombres: string;
  @IsString() apellidos: string;
  @IsOptional() @IsString() telefono?: string;
  @IsString() direccion: string;
  @IsOptional() @IsString() referencia?: string;
  @IsUUID() sectorId: string;
  @IsOptional() @IsLatitude() latitud?: number;
  @IsOptional() @IsLongitude() longitud?: number;
}

export class ActualizarClienteDto extends PartialType(CrearClienteDto) {
  @IsOptional() @IsEnum(EstadoRegistro) estado?: EstadoRegistro;
}

export class BuscarClientesDto extends PaginacionDto {
  /** Busca por cédula, nombres o apellidos */
  @IsOptional() @IsString() q?: string;
  @IsOptional() @IsUUID() sectorId?: string;
  @IsOptional() @IsUUID() rutaId?: string;
}
