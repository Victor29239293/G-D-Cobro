import { Body, Controller, HttpCode, Module, Post } from '@nestjs/common';
import { AbonosModule } from '../abonos/abonos.module.js';
import {
  Roles,
  UsuarioActual,
  type UsuarioSesion,
} from '../auth/decoradores.js';
import { CreditosModule } from '../creditos/creditos.module.js';
import { HistorialService } from './historial.service.js';
import {
  DigitarCartillaDto,
  ImportarCreditosDto,
  ImportarHistorialDto,
} from './importacion.dto.js';
import { ImportacionService } from './importacion.service.js';

@Controller('importacion')
@Roles('ADMINISTRADOR', 'SECRETARIA')
export class ImportacionController {
  constructor(
    private readonly importacion: ImportacionService,
    private readonly historial: HistorialService,
  ) {}

  @Post('creditos')
  @HttpCode(200)
  importar(
    @Body() dto: ImportarCreditosDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.importacion.importar(dto, u);
  }

  @Post('cartilla')
  digitarCartilla(
    @Body() dto: DigitarCartillaDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.importacion.digitarCartilla(dto, u);
  }

  @Post('historial')
  @HttpCode(200)
  importarHistorial(
    @Body() dto: ImportarHistorialDto,
    @UsuarioActual() u: UsuarioSesion,
  ) {
    return this.historial.importar(dto, u);
  }
}

@Module({
  imports: [CreditosModule, AbonosModule],
  controllers: [ImportacionController],
  providers: [ImportacionService, HistorialService],
})
export class ImportacionModule {}
