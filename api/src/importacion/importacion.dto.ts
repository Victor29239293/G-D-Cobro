import { OmitType } from '@nestjs/mapped-types';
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

/** Una fila de la plantilla de historial: un pago anterior de una cartilla de papel. */
export class FilaHistorialDto {
  @IsInt() @Min(1) numeroCredito: number;
  /** Opcional: si viene, debe coincidir con el cliente del crédito. */
  @IsOptional() @IsString() cedula?: string;
  @IsDateString() fecha: string;
  @IsNumberString() monto: string;
  /** Número del recibo de papel; con él se reconoce el pago si se vuelve a importar. */
  @IsOptional() @IsString() recibo?: string;
  @IsOptional() @IsIn(['EFECTIVO', 'TRANSFERENCIA']) formaPago?:
    'EFECTIVO' | 'TRANSFERENCIA';
  @IsOptional() @IsString() observacion?: string;
}

export class ImportarHistorialDto {
  @ArrayMinSize(1)
  @ArrayMaxSize(5000)
  @ValidateNested({ each: true })
  @Type(() => FilaHistorialDto)
  filas: FilaHistorialDto[];

  /** Solo valida, sin guardar */
  @IsOptional() @IsBoolean() simular?: boolean;
}

/** Un pago anotado en la cartilla, digitado en la web. */
export class PagoCartillaDto {
  @IsDateString() fecha: string;
  @IsNumberString() monto: string;
  @IsOptional() @IsString() recibo?: string;
  @IsOptional() @IsIn(['EFECTIVO', 'TRANSFERENCIA']) formaPago?:
    'EFECTIVO' | 'TRANSFERENCIA';
  @IsOptional() @IsString() observacion?: string;
}

/** Una cartilla de papel completa: los datos del crédito y todos sus pagos. */
export class DigitarCartillaDto extends OmitType(FilaImportacionDto, [
  'saldoActual',
] as const) {
  @ArrayMaxSize(500)
  @ValidateNested({ each: true })
  @Type(() => PagoCartillaDto)
  pagos: PagoCartillaDto[];
}
