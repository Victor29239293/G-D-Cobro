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
  ActualizarClienteDto,
  BuscarClientesDto,
  CrearClienteDto,
} from './clientes.dto.js';
import { ClientesService } from './clientes.service.js';

@Controller('clientes')
export class ClientesController {
  constructor(private readonly clientes: ClientesService) {}

  @Get()
  buscar(@Query() f: BuscarClientesDto, @UsuarioActual() u: UsuarioSesion) {
    return this.clientes.buscar(f, u);
  }

  @Get(':id')
  obtener(
    @Param('id', ParseUUIDPipe) id: string,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.clientes.obtener(id, u);
  }

  @Post()
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  crear(@Body() dto: CrearClienteDto) {
    return this.clientes.crear(dto);
  }

  @Patch(':id')
  @Roles('ADMINISTRADOR', 'SECRETARIA')
  actualizar(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ActualizarClienteDto,
  ) {
    return this.clientes.actualizar(id, dto);
  }
}
