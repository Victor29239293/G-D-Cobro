import { Type } from 'class-transformer';
import {
  IsEnum,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
  MinLength,
  ValidateNested,
} from 'class-validator';
import { EstadoRegistro, Rol } from '../generated/prisma/enums.js';

export class DatosCobradorDto {
  @IsString() cedula: string;
  @IsOptional() @IsString() telefono?: string;
  @Matches(/^[A-Z0-9]{1,6}$/, {
    message:
      'El prefijo de recibo debe tener de 1 a 6 letras mayúsculas o números',
  })
  prefijoRecibo: string;
  @IsOptional() @IsUUID() rutaId?: string;
}

export class CrearUsuarioDto {
  @IsString() nombre: string;
  @IsString() @Matches(/^[a-z0-9._-]{3,30}$/) usuario: string;
  @IsString() @MinLength(8) @MaxLength(200) clave: string;
  @IsEnum(Rol) rol: Rol;
  @IsOptional()
  @ValidateNested()
  @Type(() => DatosCobradorDto)
  cobrador?: DatosCobradorDto;
}

export class ActualizarUsuarioDto {
  @IsOptional() @IsString() nombre?: string;
  @IsOptional() @IsString() @MinLength(8) @MaxLength(200) clave?: string;
  @IsOptional() @IsEnum(EstadoRegistro) estado?: EstadoRegistro;
  @IsOptional() @IsUUID() rutaId?: string;
  @IsOptional() @IsString() telefono?: string;
}
