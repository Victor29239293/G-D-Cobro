import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module.js';
import { configurar } from './configurar.js';

const app = configurar(await NestFactory.create(AppModule));
await app.listen(process.env.PORT ?? 3000);
