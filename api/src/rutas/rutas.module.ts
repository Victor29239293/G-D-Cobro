import { Module } from '@nestjs/common';
import { RutasController } from './rutas.controller.js';
import { RutasService } from './rutas.service.js';

@Module({ controllers: [RutasController], providers: [RutasService] })
export class RutasModule {}
