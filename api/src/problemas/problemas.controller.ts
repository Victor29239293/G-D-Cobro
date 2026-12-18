import {
  Body,
  Controller,
  Get,
  Module,
  Param,
  ParseUUIDPipe,
  Patch,
  Query,
} from '@nestjs/common';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import {
  BuscarProblemasDto,
  CambiarEstadoProblemaDto,
} from './problemas.dto.js';
import { ProblemasService } from './problemas.service.js';

/** Bandeja del supervisor. El cobrador reporta por /sync/subida. */
@Controller('problemas')
@Roles('ADMINISTRADOR', 'SECRETARIA')
export class ProblemasController {
  constructor(private readonly problemas: ProblemasService) {}

  @Get()
  listar(@Query() f: BuscarProblemasDto) {
    return this.problemas.listar(f);
  }

  @Get(':id')
  detalle(@Param('id', ParseUUIDPipe) id: string) {
    return this.problemas.detalle(id);
  }

  @Patch(':id/estado')
  cambiarEstado(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: CambiarEstadoProblemaDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.problemas.cambiarEstado(id, dto, u);
  }
}

@Module({
  controllers: [ProblemasController],
  providers: [ProblemasService],
  exports: [ProblemasService],
})
export class ProblemasModule {}
