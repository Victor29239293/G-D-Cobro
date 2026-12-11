import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import bcrypt from 'bcryptjs';
import { AuditoriaService } from '../comun/auditoria.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { ActualizarUsuarioDto, CrearUsuarioDto } from './usuarios.dto.js';

const seleccion = {
  id: true,
  nombre: true,
  usuario: true,
  rol: true,
  estado: true,
  creadoEn: true,
  cobrador: { include: { ruta: { select: { id: true, nombre: true } } } },
} as const;

@Injectable()
export class UsuariosService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly auditoria: AuditoriaService,
  ) {}

  listar() {
    return this.prisma.usuario.findMany({
      select: seleccion,
      orderBy: { nombre: 'asc' },
    });
  }

  async crear(dto: CrearUsuarioDto, autorId: string) {
    if (dto.rol === 'COBRADOR' && !dto.cobrador) {
      throw new BadRequestException(
        'Un cobrador necesita cédula y prefijo de recibo',
      );
    }
    const usuario = await this.prisma.usuario.create({
      data: {
        nombre: dto.nombre,
        usuario: dto.usuario,
        claveHash: await bcrypt.hash(dto.clave, 10),
        rol: dto.rol,
        cobrador:
          dto.rol === 'COBRADOR' && dto.cobrador
            ? { create: dto.cobrador }
            : undefined,
      },
      select: seleccion,
    });
    await this.auditoria.registrar({
      usuarioId: autorId,
      entidad: 'usuario',
      entidadId: usuario.id,
      accion: 'crear',
    });
    return usuario;
  }

  async actualizar(id: string, dto: ActualizarUsuarioDto, autorId: string) {
    const actual = await this.prisma.usuario.findUnique({
      where: { id },
      include: { cobrador: true },
    });
    if (!actual) throw new NotFoundException('Usuario no encontrado');
    const usuario = await this.prisma.usuario.update({
      where: { id },
      data: {
        nombre: dto.nombre,
        estado: dto.estado,
        claveHash: dto.clave ? await bcrypt.hash(dto.clave, 10) : undefined,
        // Con otra clave o desactivado, las sesiones abiertas dejan de valer.
        versionSesion:
          dto.clave || (dto.estado && dto.estado !== actual.estado)
            ? { increment: 1 }
            : undefined,
        cobrador:
          actual.cobrador &&
          (dto.rutaId !== undefined || dto.telefono !== undefined)
            ? { update: { rutaId: dto.rutaId, telefono: dto.telefono } }
            : undefined,
      },
      select: seleccion,
    });
    const { clave, ...cambios } = dto;
    await this.auditoria.registrar({
      usuarioId: autorId,
      entidad: 'usuario',
      entidadId: id,
      accion: 'actualizar',
      datos: { ...cambios, cambioClave: Boolean(clave) },
    });
    return usuario;
  }
}
