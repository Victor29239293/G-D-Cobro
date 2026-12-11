import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import type { NextFunction, Request, Response } from 'express';
import { AppModule } from './app.module.js';
import { configurar } from './configurar.js';

/** En producción no se arranca con secretos de ejemplo o débiles. */
function validarEntorno() {
  if (process.env.NODE_ENV !== 'production') return;
  const secreto = process.env.JWT_SECRET ?? '';
  if (secreto.length < 32 || secreto.includes('cambia-esto'))
    throw new Error(
      'JWT_SECRET debe tener al menos 32 caracteres aleatorios en producción',
    );
}

validarEntorno();
const app = configurar(
  await NestFactory.create<NestExpressApplication>(AppModule, {
    logger: ['error', 'warn', 'log'],
  }),
);

// La web de la secretaría (web/dist) se sirve desde el mismo dominio que la API.
const carpetaWeb = process.env.WEB_DIR;
if (carpetaWeb && existsSync(join(carpetaWeb, 'index.html'))) {
  app.useStaticAssets(carpetaWeb, {
    index: false,
    // Los archivos de assets/ llevan hash en el nombre; index.html nunca se guarda en caché.
    setHeaders: (res, ruta) =>
      res.setHeader(
        'Cache-Control',
        /[\\/]assets[\\/]/.test(ruta)
          ? 'public, max-age=31536000, immutable'
          : 'no-cache',
      ),
  });
  // Rutas del navegador (/clientes, /caja...) devuelven la aplicación.
  app.use((req: Request, res: Response, next: NextFunction) => {
    if (req.method !== 'GET' || req.path.startsWith('/api')) return next();
    res.setHeader('Cache-Control', 'no-cache');
    res.sendFile(join(carpetaWeb, 'index.html'));
  });
}

app.enableShutdownHooks();
await app.listen(process.env.PORT ?? 3000);
