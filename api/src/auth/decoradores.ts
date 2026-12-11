import {
  createParamDecorator,
  ExecutionContext,
  SetMetadata,
} from '@nestjs/common';
import type { Rol } from '../generated/prisma/enums.js';

export interface UsuarioSesion {
  sub: string;
  usuario: string;
  rol: Rol;
  cobradorId?: string;
  rutaId?: string | null;
  /** Versión de sesión del usuario al emitir el token. */
  v?: number;
}

export const ES_PUBLICO = 'esPublico';
export const ROLES = 'roles';

/** Ruta sin autenticación (login, salud). */
export const Publico = () => SetMetadata(ES_PUBLICO, true);

/** Restringe la ruta a los roles indicados. */
export const Roles = (...roles: Rol[]) => SetMetadata(ROLES, roles);

export const UsuarioActual = createParamDecorator(
  (_: unknown, ctx: ExecutionContext): UsuarioSesion =>
    ctx.switchToHttp().getRequest().usuario,
);
