import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { APP_GUARD } from '@nestjs/core';
import { JwtModule } from '@nestjs/jwt';
import { ThrottlerModule } from '@nestjs/throttler';
import { AuthController } from './auth.controller.js';
import { AuthService } from './auth.service.js';
import { JwtGuard, RolesGuard } from './guards.js';

@Module({
  imports: [
    JwtModule.registerAsync({
      global: true,
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        secret: config.getOrThrow<string>('JWT_SECRET'),
        signOptions: { expiresIn: config.get('JWT_EXPIRES_IN', '12h') },
      }),
    }),
    // Intentos de login: por usuario (adivinar una clave) y por IP (probar muchos usuarios).
    ThrottlerModule.forRoot({
      skipIf: () => process.env.NODE_ENV === 'test',
      errorMessage:
        'Demasiados intentos. Espere unos minutos e intente de nuevo.',
      throttlers: [
        {
          name: 'usuario',
          ttl: 15 * 60_000,
          limit: 8,
          blockDuration: 15 * 60_000,
          getTracker: (req: { ip?: string; body?: { usuario?: unknown } }) => {
            const usuario = req.body?.usuario;
            return `${req.ip}|${typeof usuario === 'string' ? usuario.toLowerCase() : ''}`;
          },
        },
        { name: 'ip', ttl: 15 * 60_000, limit: 40 },
      ],
    }),
  ],
  controllers: [AuthController],
  providers: [
    AuthService,
    { provide: APP_GUARD, useClass: JwtGuard },
    { provide: APP_GUARD, useClass: RolesGuard },
  ],
})
export class AuthModule {}
