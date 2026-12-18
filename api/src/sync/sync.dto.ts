import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsDateString,
  IsOptional,
  ValidateNested,
} from 'class-validator';
import { RegistrarAbonoDto, RegistrarVisitaDto } from '../abonos/abonos.dto.js';
import { ReportarProblemaDto } from '../problemas/problemas.dto.js';

export class BajadaDto {
  /** Hora del servidor de la última bajada; sin ella se descarga toda la ruta */
  @IsOptional() @IsDateString() desde?: string;
}

export class SubidaDto {
  @IsArray()
  @ArrayMaxSize(500)
  @ValidateNested({ each: true })
  @Type(() => RegistrarAbonoDto)
  abonos: RegistrarAbonoDto[] = [];

  @IsArray()
  @ArrayMaxSize(500)
  @ValidateNested({ each: true })
  @Type(() => RegistrarVisitaDto)
  visitas: RegistrarVisitaDto[] = [];

  /** Opcional: las versiones anteriores de la app no lo envían. */
  @IsArray()
  @ArrayMaxSize(500)
  @ValidateNested({ each: true })
  @Type(() => ReportarProblemaDto)
  problemas: ReportarProblemaDto[] = [];
}
