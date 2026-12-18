import {
  IsDateString,
  IsEnum,
  IsLatitude,
  IsLongitude,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  MinLength,
  ValidateIf,
} from 'class-validator';
import { EstadoProblema, TipoProblema } from '../generated/prisma/enums.js';

export class ReportarProblemaDto {
  /** UUID generado en el teléfono; reenviar el mismo id no duplica el reporte */
  @IsUUID() id: string;
  @IsUUID() clienteId: string;
  @IsOptional() @IsUUID() creditoId?: string;
  @IsEnum(TipoProblema) tipo: TipoProblema;
  @IsString() @MinLength(3) @MaxLength(1000) descripcion: string;
  /** Hora del dispositivo */
  @IsDateString() fechaHora: string;
  @IsOptional() @IsLatitude() latitud?: number;
  @IsOptional() @IsLongitude() longitud?: number;
}

export class BuscarProblemasDto {
  @IsOptional() @IsEnum(EstadoProblema) estado?: EstadoProblema;
  @IsOptional() @IsUUID() rutaId?: string;
}

export class CambiarEstadoProblemaDto {
  @IsEnum(EstadoProblema) estado: EstadoProblema;
  /** Obligatoria al marcarlo resuelto: qué se hizo. */
  @ValidateIf((d: CambiarEstadoProblemaDto) => d.estado === 'RESUELTO')
  @IsString()
  @MinLength(3)
  @MaxLength(1000)
  resolucion?: string;
}
