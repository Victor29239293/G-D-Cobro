import { INestApplication, ValidationPipe } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import helmet from 'helmet';

/** Configuración común de la app (también la usan las pruebas e2e). */
export function configurar<T extends INestApplication>(app: T): T {
  const express = app as unknown as NestExpressApplication;
  // Detrás del proxy de Railway: la IP real del cliente viene en X-Forwarded-For.
  express.set('trust proxy', 1);
  // La carga inicial manda hasta 2000 créditos o 5000 pagos en un solo envío.
  express.useBodyParser('json', { limit: '2mb' });

  app.setGlobalPrefix('api');
  app.use(
    helmet({
      contentSecurityPolicy: {
        directives: {
          defaultSrc: ["'self'"],
          scriptSrc: ["'self'"],
          // MUI (emotion) inyecta estilos en línea.
          styleSrc: ["'self'", "'unsafe-inline'"],
          imgSrc: ["'self'", 'data:', 'blob:'],
          fontSrc: ["'self'", 'data:'],
          connectSrc: ["'self'"],
          objectSrc: ["'none'"],
          frameAncestors: ["'none'"],
          baseUri: ["'self'"],
          formAction: ["'self'"],
        },
      },
    }),
  );
  // La web se sirve desde el mismo dominio y la app móvil no es un navegador,
  // así que CORS solo se abre a los orígenes listados en CORS_ORIGENES.
  const origenes = (process.env.CORS_ORIGENES ?? '')
    .split(',')
    .map((o) => o.trim())
    .filter(Boolean);
  if (origenes.length) app.enableCors({ origin: origenes });
  else if (process.env.NODE_ENV !== 'production') app.enableCors();

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );
  return app;
}
