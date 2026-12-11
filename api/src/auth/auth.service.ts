import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import bcrypt from 'bcryptjs';
import { PrismaService } from '../prisma/prisma.service.js';
import { UsuarioSesion } from './decoradores.js';

// Se compara contra este hash cuando el usuario no existe, para que el tiempo de
// respuesta no revele qué usuarios existen.
const HASH_FICTICIO = bcrypt.hashSync('clave-ficticia', 10);

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
  ) {}

  async login(usuario: string, clave: string) {
    const encontrado = await this.prisma.usuario.findUnique({
      where: { usuario },
      include: { cobrador: true },
    });
    const claveOk = await bcrypt.compare(
      clave,
      encontrado?.claveHash ?? HASH_FICTICIO,
    );
    const valido = encontrado && encontrado.estado === 'ACTIVO' && claveOk;
    if (!valido) throw new UnauthorizedException('Usuario o clave incorrectos');

    const sesion: UsuarioSesion = {
      sub: encontrado.id,
      usuario: encontrado.usuario,
      rol: encontrado.rol,
      cobradorId: encontrado.cobrador?.id,
      rutaId: encontrado.cobrador?.rutaId ?? null,
      v: encontrado.versionSesion,
    };
    return {
      // El cobrador trabaja días sin señal: su sesión dura más (desactivarlo en la web la corta en la próxima sincronización).
      accessToken: await this.jwt.signAsync(
        sesion,
        encontrado.rol === 'COBRADOR'
          ? { expiresIn: this.config.get('JWT_EXPIRES_IN_COBRADOR', '7d') }
          : {},
      ),
      usuario: {
        id: encontrado.id,
        nombre: encontrado.nombre,
        rol: encontrado.rol,
        cobrador: encontrado.cobrador,
      },
    };
  }
}
