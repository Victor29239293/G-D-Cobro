import {
  Body,
  Controller,
  Get,
  HttpCode,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ThrottlerGuard } from '@nestjs/throttler';
import { IsString, MaxLength, MinLength } from 'class-validator';
import { AuthService } from './auth.service.js';
import { Publico, UsuarioActual, type UsuarioSesion } from './decoradores.js';

class LoginDto {
  @IsString() @MaxLength(60) usuario: string;
  @IsString() @MinLength(4) @MaxLength(200) clave: string;
}

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Publico()
  @UseGuards(ThrottlerGuard)
  @Post('login')
  @HttpCode(200)
  login(@Body() dto: LoginDto) {
    return this.auth.login(dto.usuario, dto.clave);
  }

  @Get('yo')
  yo(@UsuarioActual() usuario: UsuarioSesion) {
    return usuario;
  }
}
