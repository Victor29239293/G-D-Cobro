import { Type } from 'class-transformer';
import {
  ArrayMinSize,
  IsDateString,
  IsEnum,
  IsInt,
  IsNumberString,
  IsOptional,
  IsString,
  IsUUID,
  Max,
  Min,
  ValidateNested,
} from 'class-validator';
import { PaginacionDto } from '../comun/paginacion.js';
import { EstadoCredito, Frecuencia } from '../generated/prisma/enums.js';

export class DetalleCreditoDto {
  @IsUUID() articuloId: string;
  @IsOptional() @IsString() serie?: string;
  @IsNumberString() precio: string;
}

export class CrearCreditoDto {
  @IsUUID() clienteId: string;
  @IsDateString() fechaCredito: string;
  @IsInt() @Min(1) @Max(60) plazo: number;
  /** Cuota mensual fija, ej. "40.00" en un crédito 12 × 40 */
  @IsNumberString() valorCuotaMensual: string;
  @IsOptional() @IsNumberString() entrada?: string;
  @IsEnum(Frecuencia) frecuencia: Frecuencia;
  @IsOptional() @IsUUID() cobradorId?: string;
  @IsOptional() @IsString() observacion?: string;
  @ArrayMinSize(1)
  @ValidateNested({ each: true })
  @Type(() => DetalleCreditoDto)
  detalles: DetalleCreditoDto[];
}

export class CambiarFrecuenciaDto {
  @IsEnum(Frecuencia) frecuencia: Frecuencia;
}

export class BuscarCreditosDto extends PaginacionDto {
  @IsOptional() @IsString() q?: string;
  @IsOptional() @IsEnum(EstadoCredito) estado?: EstadoCredito;
  @IsOptional() @IsUUID() clienteId?: string;
  @IsOptional() @IsUUID() rutaId?: string;
}
