import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
} from '@nestjs/common';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import { ActualizarUsuarioDto, CrearUsuarioDto } from './usuarios.dto.js';
import { UsuariosService } from './usuarios.service.js';

@Controller('usuarios')
@Roles('ADMINISTRADOR')
export class UsuariosController {
  constructor(private readonly usuarios: UsuariosService) {}

  @Get()
  listar() {
    return this.usuarios.listar();
  }

  @Post()
  crear(@Body() dto: CrearUsuarioDto, @UsuarioActual() u: UsuarioSesion) {
    return this.usuarios.crear(dto, u.sub);
  }

  @Patch(':id')
  actualizar(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ActualizarUsuarioDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.usuarios.actualizar(id, dto, u.sub);
  }
}
