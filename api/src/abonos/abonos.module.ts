import { Module } from '@nestjs/common';
import { CreditosModule } from '../creditos/creditos.module.js';
import { AbonosController } from './abonos.controller.js';
import { AbonosService } from './abonos.service.js';

@Module({
  imports: [CreditosModule],
  controllers: [AbonosController],
  providers: [AbonosService],
  exports: [AbonosService],
})
export class AbonosModule {}
