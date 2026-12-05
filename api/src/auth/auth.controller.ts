import { Body, Controller, Get, HttpCode, Post } from '@nestjs/common';
import { IsString, MinLength } from 'class-validator';
import { AuthService } from './auth.service.js';
import { Publico, UsuarioActual, type UsuarioSesion } from './decoradores.js';

class LoginDto {
  @IsString() usuario: string;
  @IsString() @MinLength(4) clave: string;
}

@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Publico()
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
