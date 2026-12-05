import {
  IsDateString,
  IsEnum,
  IsLatitude,
  IsLongitude,
  IsNumberString,
  IsOptional,
  IsString,
  IsUUID,
  MinLength,
} from 'class-validator';
import { FormaPago, ResultadoVisita } from '../generated/prisma/enums.js';

export class RegistrarAbonoDto {
  /** UUID generado en el teléfono; reenviar el mismo id no duplica el pago */
  @IsUUID() id: string;
  @IsUUID() creditoId: string;
  @IsNumberString() monto: string;
  @IsOptional() @IsEnum(FormaPago) formaPago?: FormaPago;
  /** Hora del dispositivo */
  @IsDateString() fechaHora: string;
  /** Prefijo del cobrador + correlativo, ej. "R1A-000123". Si falta (oficina), se genera. */
  @IsOptional() @IsString() numeroRecibo?: string;
  @IsOptional() @IsLatitude() latitud?: number;
  @IsOptional() @IsLongitude() longitud?: number;
  @IsOptional() @IsString() observacion?: string;
}

export class AnularAbonoDto {
  @IsString() @MinLength(5) motivo: string;
}

export class BuscarAbonosDto {
  @IsOptional() @IsUUID() cobradorId?: string;
  @IsOptional() @IsUUID() creditoId?: string;
  /** Día en hora de Ecuador, AAAA-MM-DD */
  @IsOptional() @IsDateString() fecha?: string;
}

export class RegistrarVisitaDto {
  @IsUUID() id: string;
  @IsUUID() clienteId: string;
  @IsOptional() @IsUUID() creditoId?: string;
  @IsDateString() fechaHora: string;
  @IsEnum(ResultadoVisita) resultado: ResultadoVisita;
  @IsOptional() @IsDateString() fechaPromesa?: string;
  @IsOptional() @IsString() observacion?: string;
  @IsOptional() @IsLatitude() latitud?: number;
  @IsOptional() @IsLongitude() longitud?: number;
  @IsOptional() @IsUUID() abonoId?: string;
}
