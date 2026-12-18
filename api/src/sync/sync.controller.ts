import {
  Body,
  Controller,
  Get,
  HttpCode,
  Module,
  Post,
  Query,
} from '@nestjs/common';
import { AbonosModule } from '../abonos/abonos.module.js';
import { ProblemasModule } from '../problemas/problemas.controller.js';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import { BajadaDto, SubidaDto } from './sync.dto.js';
import { SyncService } from './sync.service.js';

@Controller('sync')
@Roles('COBRADOR')
export class SyncController {
  constructor(private readonly sync: SyncService) {}

  @Get('bajada')
  bajada(@Query() q: BajadaDto, @UsuarioActual() u: UsuarioSesion) {
    return this.sync.bajada(u, q.desde);
  }

  @Post('subida')
  @HttpCode(200)
  subida(@Body() dto: SubidaDto, @UsuarioActual() u: UsuarioSesion) {
    return this.sync.subida(dto, u);
  }
}

@Module({
  imports: [AbonosModule, ProblemasModule],
  controllers: [SyncController],
  providers: [SyncService],
})
export class SyncModule {}
