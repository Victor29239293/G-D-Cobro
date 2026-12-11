import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import type { Rol } from '../generated/prisma/enums.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { ES_PUBLICO, ROLES, UsuarioSesion } from './decoradores.js';

@Injectable()
export class JwtGuard implements CanActivate {
  constructor(
    private readonly jwt: JwtService,
    private readonly reflector: Reflector,
    private readonly prisma: PrismaService,
  ) {}

  async canActivate(ctx: ExecutionContext): Promise<boolean> {
    const publico = this.reflector.getAllAndOverride<boolean>(ES_PUBLICO, [
      ctx.getHandler(),
      ctx.getClass(),
    ]);
    if (publico) return true;
    const req = ctx.switchToHttp().getRequest();
    const [tipo, token] = (req.headers.authorization ?? '').split(' ');
    if (tipo !== 'Bearer' || !token)
      throw new UnauthorizedException('Falta el token de acceso');
    let sesion: UsuarioSesion;
    try {
      sesion = await this.jwt.verifyAsync<UsuarioSesion>(token);
    } catch {
      throw new UnauthorizedException('Token inválido o vencido');
    }
    // El token dura días: estado, rol y ruta se leen de la base en cada petición, y un
    // cambio de clave o de estado anula los tokens emitidos antes (versionSesion).
    const actual = await this.prisma.usuario.findUnique({
      where: { id: sesion.sub },
      select: {
        estado: true,
        rol: true,
        versionSesion: true,
        cobrador: { select: { id: true, rutaId: true } },
      },
    });
    if (actual?.estado !== 'ACTIVO' || (sesion.v ?? 0) !== actual.versionSesion)
      throw new UnauthorizedException('La sesión ya no es válida');
    req.usuario = {
      sub: sesion.sub,
      usuario: sesion.usuario,
      rol: actual.rol,
      cobradorId: actual.cobrador?.id,
      rutaId: actual.cobrador?.rutaId ?? null,
    } satisfies UsuarioSesion;
    return true;
  }
}

@Injectable()
export class RolesGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(ctx: ExecutionContext): boolean {
    const roles = this.reflector.getAllAndOverride<Rol[]>(ROLES, [
      ctx.getHandler(),
      ctx.getClass(),
    ]);
    if (!roles?.length) return true;
    const usuario: UsuarioSesion | undefined = ctx
      .switchToHttp()
      .getRequest().usuario;
    if (!usuario) return true; // ruta pública
    if (!roles.includes(usuario.rol))
      throw new ForbiddenException('No tiene permiso para esta acción');
    return true;
  }
}
