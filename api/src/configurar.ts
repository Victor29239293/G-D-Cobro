import { INestApplication, ValidationPipe } from '@nestjs/common';

/** Configuración común de la app (también la usan las pruebas e2e). */
export function configurar<T extends INestApplication>(app: T): T {
  app.setGlobalPrefix('api');
  app.enableCors();
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
    }),
  );
  return app;
}
