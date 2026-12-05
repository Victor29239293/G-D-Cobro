import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { IsDateString } from 'class-validator';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import {
  AnularAbonoDto,
  BuscarAbonosDto,
  RegistrarAbonoDto,
  RegistrarVisitaDto,
} from './abonos.dto.js';
import { AbonosService } from './abonos.service.js';

class FechaDto {
  @IsDateString() fecha: string;
}

@Controller()
export class AbonosController {
  constructor(private readonly abonos: AbonosService) {}

  @Get('abonos')
  listar(@Query() f: BuscarAbonosDto, @UsuarioActual() u: UsuarioSesion) {
    return this.abonos.listar(f, u);
  }

  @Get('abonos/resumen-dia')
  resumenDia(@Query() q: FechaDto, @UsuarioActual() u: UsuarioSesion) {
    return this.abonos.resumenDia(q.fecha, u);
  }

  @Post('abonos')
  registrar(@Body() dto: RegistrarAbonoDto, @UsuarioActual() u: UsuarioSesion) {
    return this.abonos.registrar(dto, u);
  }

  @Post('abonos/:id/anular')
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  anular(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AnularAbonoDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.abonos.anular(id, dto.motivo, u);
  }

  @Post('visitas')
  @Roles('COBRADOR')
  registrarVisita(
    @Body() dto: RegistrarVisitaDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.abonos.registrarVisita(dto, u);
  }
}
