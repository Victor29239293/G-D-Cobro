import { Global, Injectable, Module } from '@nestjs/common';
import { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';

type Tx = Prisma.TransactionClient | PrismaService;

@Injectable()
export class AuditoriaService {
  constructor(private readonly prisma: PrismaService) {}

  registrar(
    datos: {
      usuarioId?: string;
      entidad: string;
      entidadId: string;
      accion: string;
      datos?: unknown;
    },
    tx: Tx = this.prisma,
  ) {
    return tx.auditoria.create({
      data: {
        usuarioId: datos.usuarioId,
        entidad: datos.entidad,
        entidadId: datos.entidadId,
        accion: datos.accion,
        datos:
          datos.datos === undefined
            ? undefined
            : (JSON.parse(
                JSON.stringify(datos.datos),
              ) as Prisma.InputJsonValue),
      },
    });
  }
}

@Global()
@Module({ providers: [AuditoriaService], exports: [AuditoriaService] })
export class AuditoriaModule {}
