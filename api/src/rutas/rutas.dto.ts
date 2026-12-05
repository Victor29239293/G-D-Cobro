import { PartialType } from '@nestjs/mapped-types';
import {
  ArrayUnique,
  IsArray,
  IsInt,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  Min,
} from 'class-validator';

export class CrearRutaDto {
  @IsString() nombre: string;
  @IsString() grupoCobro: string;
  /** Días ISO: 1 = lunes ... 7 = domingo */
  @IsArray()
  @ArrayUnique()
  @IsInt({ each: true })
  @Min(1, { each: true })
  @Max(7, { each: true })
  diasCobro: number[];
  @IsArray()
  @ArrayUnique()
  @IsInt({ each: true })
  @Min(1, { each: true })
  @Max(7, { each: true })
  diasRepaso: number[];
}
export class ActualizarRutaDto extends PartialType(CrearRutaDto) {}

export class CrearSectorDto {
  @IsString() nombre: string;
  @IsUUID() rutaId: string;
  @IsOptional() @IsInt() @Min(0) orden?: number;
}
export class ActualizarSectorDto extends PartialType(CrearSectorDto) {}
