import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AbonosModule } from './abonos/abonos.module.js';
import { AppController } from './app.controller.js';
import { ConsultasModule } from './auditoria/auditoria.module.js';
import { CajaModule } from './caja/caja.module.js';
import { ImportacionModule } from './importacion/importacion.module.js';
import { ArticulosModule } from './articulos/articulos.controller.js';
import { AuthModule } from './auth/auth.module.js';
import { ClientesModule } from './clientes/clientes.module.js';
import { AuditoriaModule } from './comun/auditoria.service.js';
import { CreditosModule } from './creditos/creditos.module.js';
import { PrismaModule } from './prisma/prisma.module.js';
import { ProblemasModule } from './problemas/problemas.controller.js';
import { RutasModule } from './rutas/rutas.module.js';
import { SyncModule } from './sync/sync.controller.js';
import { UsuariosModule } from './usuarios/usuarios.module.js';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    PrismaModule,
    AuditoriaModule,
    AuthModule,
    UsuariosModule,
    RutasModule,
    ClientesModule,
    ArticulosModule,
    CreditosModule,
    AbonosModule,
    SyncModule,
    CajaModule,
    ImportacionModule,
    ProblemasModule,
    ConsultasModule,
  ],
  controllers: [AppController],
})
export class AppModule {}
