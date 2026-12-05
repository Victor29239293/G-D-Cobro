import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsBoolean,
  IsDateString,
  IsIn,
  IsInt,
  IsNumberString,
  IsOptional,
  IsString,
  Max,
  Min,
  ValidateNested,
} from 'class-validator';

/** Una fila de la plantilla de carga inicial: un crédito vigente de una cartilla de papel. */
export class FilaImportacionDto {
  @IsString() cedula: string;
  @IsString() nombres: string;
  @IsString() apellidos: string;
  @IsOptional() @IsString() telefono?: string;
  @IsString() direccion: string;
  @IsOptional() @IsString() referencia?: string;
  @IsString() ruta: string;
  @IsString() sector: string;
  @IsOptional() @IsInt() @Min(1) numeroCredito?: number;
  @IsDateString() fechaCredito: string;
  @IsString() articulo: string;
  @IsOptional() @IsString() marca?: string;
  @IsOptional() @IsString() modelo?: string;
  @IsOptional() @IsString() serie?: string;
  @IsInt() @Min(1) @Max(60) plazo: number;
  @IsNumberString() cuotaMensual: string;
  @IsOptional() @IsNumberString() entrada?: string;
  @IsIn(['SEMANAL', 'QUINCENAL', 'MENSUAL']) frecuencia:
    'SEMANAL' | 'QUINCENAL' | 'MENSUAL';
  /** Lo que el cliente debe hoy según la cartilla */
  @IsNumberString() saldoActual: string;
}

export class ImportarCreditosDto {
  @ArrayMinSize(1)
  @ArrayMaxSize(2000)
  @ValidateNested({ each: true })
  @Type(() => FilaImportacionDto)
  filas: FilaImportacionDto[];

  /** Solo valida, sin guardar */
  @IsOptional() @IsBoolean() simular?: boolean;
}
