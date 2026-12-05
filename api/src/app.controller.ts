import { Controller, Get } from '@nestjs/common';
import { Publico } from './auth/decoradores.js';
import { PrismaService } from './prisma/prisma.service.js';

@Controller()
export class AppController {
  constructor(private readonly prisma: PrismaService) {}

  @Publico()
  @Get('salud')
  async salud() {
    await this.prisma.$queryRaw`SELECT 1`;
    return { estado: 'ok', hora: new Date().toISOString() };
  }
}
