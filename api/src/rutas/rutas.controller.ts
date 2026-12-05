import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import { Roles } from '../auth/decoradores.js';
import {
  ActualizarRutaDto,
  ActualizarSectorDto,
  CrearRutaDto,
  CrearSectorDto,
} from './rutas.dto.js';
import { RutasService } from './rutas.service.js';

@Controller()
@Roles('ADMINISTRADOR', 'SECRETARIA')
export class RutasController {
  constructor(private readonly rutas: RutasService) {}

  @Get('rutas')
  listar() {
    return this.rutas.listar();
  }

  @Post('rutas')
  crear(@Body() dto: CrearRutaDto) {
    return this.rutas.crear(dto);
  }

  @Patch('rutas/:id')
  actualizar(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ActualizarRutaDto,
  ) {
    return this.rutas.actualizar(id, dto);
  }

  @Post('sectores')
  crearSector(@Body() dto: CrearSectorDto) {
    return this.rutas.crearSector(dto);
  }

  @Patch('sectores/:id')
  actualizarSector(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ActualizarSectorDto,
  ) {
    return this.rutas.actualizarSector(id, dto);
  }
}
