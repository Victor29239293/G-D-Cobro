import { ForbiddenException } from '@nestjs/common';
import type { UsuarioSesion } from '../auth/decoradores.js';
import type { Prisma } from '../generated/prisma/client.js';

/**
 * Filtro de clientes según quién consulta: el cobrador solo ve su ruta
 * (el filtro se aplica en el servidor, no solo en la app).
 */
export function ambitoClientes(
  usuario: UsuarioSesion,
): Prisma.ClienteWhereInput {
  if (usuario.rol !== 'COBRADOR') return {};
  if (!usuario.rutaId)
    throw new ForbiddenException('El cobrador no tiene una ruta asignada');
  return { sector: { rutaId: usuario.rutaId } };
}

export function ambitoCreditos(
  usuario: UsuarioSesion,
): Prisma.CreditoWhereInput {
  return usuario.rol === 'COBRADOR' ? { cliente: ambitoClientes(usuario) } : {};
}
