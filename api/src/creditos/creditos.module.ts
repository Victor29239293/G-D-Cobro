import { Module } from '@nestjs/common';
import { CreditosController } from './creditos.controller.js';
import { CreditosService } from './creditos.service.js';

@Module({
  controllers: [CreditosController],
  providers: [CreditosService],
  exports: [CreditosService],
})
export class CreditosModule {}
