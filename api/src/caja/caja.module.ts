import { Body, Controller, Get, Module, Post, Query } from '@nestjs/common';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import { FechaDto, RegistrarEntregaDto } from './caja.dto.js';
import { CajaService } from './caja.service.js';

@Controller('caja')
@Roles('ADMINISTRADOR', 'SECRETARIA')
export class CajaController {
  constructor(private readonly caja: CajaService) {}

  @Get('cuadre')
  cuadre(@Query() q: FechaDto) {
    return this.caja.cuadre(q.fecha);
  }

  @Post('entregas')
  registrarEntrega(
    @Body() dto: RegistrarEntregaDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.caja.registrarEntrega(dto, u);
  }
}

@Module({ controllers: [CajaController], providers: [CajaService] })
export class CajaModule {}
