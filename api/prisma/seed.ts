/**
 * Datos iniciales para desarrollo: un administrador, una secretaria,
 * 3 rutas con sus sectores y un cobrador por ruta.
 * Claves de prueba: "admin123", "secre123", "cobra123". Cámbielas en producción.
 */
import 'dotenv/config';
import { PrismaPg } from '@prisma/adapter-pg';
import bcrypt from 'bcryptjs';
import { PrismaClient } from '../src/generated/prisma/client.js';

const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL! }) });

async function usuario(usuario: string, nombre: string, clave: string, rol: 'ADMINISTRADOR' | 'SECRETARIA' | 'COBRADOR') {
  return prisma.usuario.upsert({
    where: { usuario },
    update: {},
    create: { usuario, nombre, rol, claveHash: await bcrypt.hash(clave, 10) },
  });
}

async function main() {
  await usuario('admin', 'Administrador', 'admin123', 'ADMINISTRADOR');
  await usuario('secretaria', 'Secretaría', 'secre123', 'SECRETARIA');

  // Días ISO: 1 = lunes ... 7 = domingo. Ajustar a los días reales de cada ruta.
  const rutas = [
    { nombre: 'Ruta 1', grupoCobro: 'Grupo 1', diasCobro: [1, 2], diasRepaso: [3] },
    { nombre: 'Ruta 2', grupoCobro: 'Grupo 2', diasCobro: [3, 4], diasRepaso: [5] },
    { nombre: 'Ruta 3', grupoCobro: 'Grupo 3', diasCobro: [5, 6], diasRepaso: [1] },
  ];
  for (const [i, datos] of rutas.entries()) {
    const ruta = await prisma.ruta.upsert({ where: { nombre: datos.nombre }, update: {}, create: datos });
    for (const [orden, nombre] of ['Sector A', 'Sector B'].entries()) {
      await prisma.sector.upsert({
        where: { rutaId_nombre: { rutaId: ruta.id, nombre } },
        update: {},
        create: { nombre, rutaId: ruta.id, orden },
      });
    }
    const u = await usuario(`cobrador${i + 1}`, `Cobrador ${i + 1}`, 'cobra123', 'COBRADOR');
    await prisma.cobrador.upsert({
      where: { usuarioId: u.id },
      update: {},
      create: { usuarioId: u.id, cedula: `09000000${i + 1}0`, prefijoRecibo: `R${i + 1}`, rutaId: ruta.id },
    });
  }
  console.log('Datos iniciales cargados');
}

main().finally(() => prisma.$disconnect());
