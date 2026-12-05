import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import {
  BuscarCreditosDto,
  CambiarFrecuenciaDto,
  CrearCreditoDto,
} from './creditos.dto.js';
import { CreditosService } from './creditos.service.js';

@Controller('creditos')
export class CreditosController {
  constructor(private readonly creditos: CreditosService) {}

  @Get()
  buscar(@Query() f: BuscarCreditosDto, @UsuarioActual() u: UsuarioSesion) {
    return this.creditos.buscar(f, u);
  }

  @Get(':id')
  cartilla(
    @Param('id', ParseUUIDPipe) id: string,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.creditos.cartilla(id, u);
  }

  @Post()
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  crear(@Body() dto: CrearCreditoDto, @UsuarioActual() u: UsuarioSesion) {
    return this.creditos.crear(dto, u);
  }

  @Patch(':id/frecuencia')
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  cambiarFrecuencia(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: CambiarFrecuenciaDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.creditos.cambiarFrecuencia(id, dto, u);
  }

  @Post('recalcular-mora')
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  recalcularMora() {
    return this.creditos.recalcularTodos();
  }
}
