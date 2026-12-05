import {
  IsDateString,
  IsNumberString,
  IsOptional,
  IsString,
  IsUUID,
} from 'class-validator';

export class RegistrarEntregaDto {
  @IsUUID() cobradorId: string;
  @IsDateString() fecha: string;
  @IsNumberString() efectivoEntregado: string;
  @IsOptional() @IsString() observacion?: string;
}

export class FechaDto {
  @IsDateString() fecha: string;
}
