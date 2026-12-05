import { Body, Controller, HttpCode, Module, Post } from '@nestjs/common';
import { AbonosModule } from '../abonos/abonos.module.js';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import { CreditosModule } from '../creditos/creditos.module.js';
import { ImportarCreditosDto } from './importacion.dto.js';
import { ImportacionService } from './importacion.service.js';

@Controller('importacion')
@Roles('ADMINISTRADOR', 'SECRETARIA')
export class ImportacionController {
  constructor(private readonly importacion: ImportacionService) {}

  @Post('creditos')
  @HttpCode(200)
  importar(
    @Body() dto: ImportarCreditosDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.importacion.importar(dto, u);
  }
}

@Module({
  imports: [CreditosModule, AbonosModule],
  controllers: [ImportacionController],
  providers: [ImportacionService],
})
export class ImportacionModule {}
