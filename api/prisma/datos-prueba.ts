/**
 * Datos de prueba: 40 clientes y 250 créditos repartidos en las 3 rutas del seed,
 * con historial de abonos (al día, atrasados, sin pagos y algunos cancelados).
 *
 * Usa la API (no la base directa) para que cuotas, saldos y mora salgan de las mismas
 * reglas de negocio. Requiere la API encendida y el seed cargado:
 *   npm run start:dev      (en otra terminal)
 *   npm run db:pruebas
 *
 * Las cédulas de prueba empiezan con "99" (no es código de provincia) para reconocerlas.
 * Variable opcional: API_URL (por defecto http://localhost:3000).
 */
import { randomUUID } from 'node:crypto';

const API = `${process.env.API_URL ?? 'http://localhost:3000'}/api`;
// Nunca contra un servidor real: los datos de prueba se mezclarían con los de los clientes.
if (!/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(process.env.API_URL ?? 'http://localhost:3000')) {
  throw new Error('db:pruebas solo se ejecuta contra una API local (localhost)');
}
const CLIENTES = 40;
const CREDITOS = 250;

// Generador con semilla: los mismos datos en cada carga.
let semilla = 20261205;
function azar() {
  semilla = (semilla + 0x6d2b79f5) | 0;
  let t = Math.imul(semilla ^ (semilla >>> 15), 1 | semilla);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}
const entero = (min: number, max: number) => min + Math.floor(azar() * (max - min + 1));
const elegir = <T>(lista: readonly T[]) => lista[Math.floor(azar() * lista.length)];

let token = '';
async function api<T = any>(metodo: string, ruta: string, cuerpo?: unknown): Promise<T> {
  const r = await fetch(`${API}${ruta}`, {
    method: metodo,
    headers: { 'Content-Type': 'application/json', ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: cuerpo === undefined ? undefined : JSON.stringify(cuerpo),
  });
  const datos = await r.json().catch(() => null);
  if (!r.ok) throw new Error(`${metodo} ${ruta} → ${r.status}: ${JSON.stringify(datos?.message ?? datos)}`);
  return datos as T;
}

/** Ejecuta las tareas con un máximo de `limite` a la vez. */
async function enParalelo<T>(items: T[], limite: number, tarea: (item: T, i: number) => Promise<void>) {
  let siguiente = 0;
  await Promise.all(
    Array.from({ length: limite }, async () => {
      while (siguiente < items.length) {
        const i = siguiente++;
        await tarea(items[i], i);
      }
    }),
  );
}

const NOMBRES = ['María', 'José', 'Luis', 'Ana', 'Carlos', 'Rosa', 'Jorge', 'Carmen', 'Pedro', 'Gloria', 'Miguel', 'Patricia',
  'Juan', 'Mercedes', 'Fernando', 'Lucía', 'Ramón', 'Teresa', 'Víctor', 'Elena', 'Segundo', 'Narcisa', 'Wilson', 'Fátima'];
const APELLIDOS = ['Andrade', 'Bravo', 'Cedeño', 'Delgado', 'Espinoza', 'Franco', 'García', 'Holguín', 'Intriago', 'Jaramillo',
  'León', 'Macías', 'Navarrete', 'Ortiz', 'Pincay', 'Quimís', 'Ramírez', 'Suárez', 'Torres', 'Vera', 'Villacís', 'Zambrano', 'Plúas', 'Mora'];
const CALLES = ['Av. 25 de Julio', 'Calle Bolívar', 'Av. Principal', 'Calle Sucre', 'Av. Olmedo', 'Calle Rocafuerte', 'Mz. 4', 'Calle 10 de Agosto',
  'Av. Quito', 'Calle Chile', 'Calle Colón', 'Av. Machala'];
const REFERENCIAS = ['Frente a la tienda', 'Junto a la iglesia', 'Casa de dos pisos color verde', 'Diagonal al parque',
  'Al lado de la farmacia', 'Portón negro', 'Esquina, casa amarilla', null, null, null];

const ARTICULOS = [
  { descripcion: 'Refrigeradora', marca: 'Indurama', modelo: 'RI-480' },
  { descripcion: 'Lavadora', marca: 'LG', modelo: 'WT13' },
  { descripcion: 'Cocina 4 quemadores', marca: 'Mabe', modelo: 'EM5' },
  { descripcion: 'Televisor 50"', marca: 'Samsung', modelo: 'UN50' },
  { descripcion: 'Televisor 32"', marca: 'TCL', modelo: 'L32' },
  { descripcion: 'Celular', marca: 'Samsung', modelo: 'A15' },
  { descripcion: 'Colchón 2 plazas', marca: 'Chaide', modelo: 'Imperial' },
  { descripcion: 'Juego de sala', marca: 'Muebles Cía', modelo: '3-2-1' },
  { descripcion: 'Licuadora', marca: 'Oster', modelo: 'BLST' },
  { descripcion: 'Equipo de sonido', marca: 'Sony', modelo: 'MHC' },
  { descripcion: 'Motocicleta', marca: 'Shineray', modelo: 'XY150' },
  { descripcion: 'Comedor 6 puestos', marca: 'Muebles Cía', modelo: 'Roble' },
] as const;

// Plazo × cuota mensual (en dólares), como las cartillas.
const PLANES = [[12, 40], [12, 40], [12, 40], [12, 30], [10, 50], [15, 40], [6, 25], [18, 60], [12, 20], [24, 80]] as const;
const FRECUENCIAS = ['SEMANAL', 'SEMANAL', 'QUINCENAL', 'MENSUAL'] as const;

/** Último día del mes `desplazamiento` meses después de `base` (como el servidor). */
function finDeMes(base: Date, desplazamiento: number) {
  return new Date(Date.UTC(base.getUTCFullYear(), base.getUTCMonth() + desplazamiento + 1, 0));
}

async function main() {
  token = (await api<{ accessToken: string }>('POST', '/auth/login', { usuario: 'admin', clave: 'admin123' })).accessToken;

  const ya = await api<any>('GET', '/clientes?q=9900000001');
  if ((ya.datos ?? ya.items ?? ya).length > 0) {
    console.log('Los datos de prueba ya están cargados (existe la cédula 9900000001). No se cargó nada.');
    return;
  }

  const rutas = await api<any[]>('GET', '/rutas');
  if (rutas.length === 0) throw new Error('No hay rutas: ejecute primero npm run db:seed');

  console.log('Creando artículos…');
  const articulos: { id: string }[] = [];
  for (const a of ARTICULOS) articulos.push(await api('POST', '/articulos', a));

  console.log(`Creando ${CLIENTES} clientes…`);
  const clientes: { id: string; cobradorId?: string }[] = [];
  for (let i = 0; i < CLIENTES; i++) {
    const ruta = rutas[i % rutas.length];
    const sector = ruta.sectores[Math.floor(i / rutas.length) % ruta.sectores.length];
    const c = await api('POST', '/clientes', {
      cedula: `99${String(i + 1).padStart(8, '0')}`,
      nombres: `${elegir(NOMBRES)}${azar() < 0.3 ? ` ${elegir(NOMBRES)}` : ''}`,
      apellidos: `${elegir(APELLIDOS)} ${elegir(APELLIDOS)}`,
      telefono: `09${entero(10000000, 99999999)}`,
      direccion: `${elegir(CALLES)} ${entero(100, 999)}${azar() < 0.4 ? ` y calle ${entero(1, 30)}` : ''}`,
      referencia: elegir(REFERENCIAS) ?? undefined,
      sectorId: sector.id,
    });
    clientes.push({ id: c.id, cobradorId: ruta.cobradores[0]?.id });
  }

  // Cada cliente recibe al menos un crédito; el resto se reparte al azar.
  const asignados = Array.from({ length: CREDITOS }, (_, i) => (i < CLIENTES ? clientes[i] : elegir(clientes)));
  const hoy = new Date();
  const ayer = new Date(Date.UTC(hoy.getUTCFullYear(), hoy.getUTCMonth(), hoy.getUTCDate() - 1, 15));
  const perfiles = { alDia: 0, atrasado: 0, sinPagos: 0, cancelado: 0 };
  let abonos = 0;

  console.log(`Creando ${CREDITOS} créditos con sus abonos (puede tardar un minuto)…`);
  await enParalelo(asignados, 6, async (cliente, i) => {
    const [plazo, cuota] = elegir(PLANES);
    const entrada = azar() < 0.25 ? elegir([20, 50, 100]) : 0;
    const total = entrada + plazo * cuota;
    const mesesAtras = entero(1, 10);
    const fecha = new Date(Date.UTC(hoy.getUTCFullYear(), hoy.getUTCMonth() - mesesAtras, entero(1, 28)));
    // Uno o dos artículos cuyos precios suman el total del crédito.
    const dos = azar() < 0.3;
    const primero = dos ? Math.round(total * 0.6) : total;
    const detalles = [primero, ...(dos ? [total - primero] : [])].map((precio) => ({
      articuloId: elegir(articulos).id,
      serie: `SN${entero(100000, 999999)}`,
      precio: precio.toFixed(2),
    }));
    const credito = await api('POST', '/creditos', {
      clienteId: cliente.id,
      fechaCredito: fecha.toISOString().slice(0, 10),
      plazo,
      valorCuotaMensual: cuota.toFixed(2),
      entrada: entrada.toFixed(2),
      frecuencia: elegir(FRECUENCIAS),
      cobradorId: cliente.cobradorId,
      observacion: 'Dato de prueba',
      detalles,
    });

    // Cuotas ya vencidas (fin de mes anterior a hoy) y perfil de pago.
    const vencidas = Array.from({ length: plazo }, (_, n) => finDeMes(fecha, n + 1)).filter((v) => v < hoy).length;
    const r = azar();
    const perfil = i % 40 === 7 ? 'cancelado' : r < 0.55 ? 'alDia' : r < 0.85 ? 'atrasado' : 'sinPagos';
    perfiles[perfil]++;
    const pagar =
      perfil === 'cancelado' ? plazo * cuota
      : perfil === 'alDia' ? Math.min(plazo, vencidas) * cuota + (vencidas < plazo ? cuota * elegir([0, 0.25, 0.5, 1]) : 0)
      : perfil === 'atrasado' ? Math.max(0, vencidas - entero(1, 2)) * cuota
      : 0;

    // Abonos de una cuota (o menos), repartidos entre la fecha del crédito y ayer.
    let restante = Math.round(pagar * 100);
    const montos: number[] = [];
    while (restante > 0) {
      const m = Math.min(restante, cuota * 100 * elegir([0.5, 1, 1]));
      montos.push(m);
      restante -= m;
    }
    const inicio = fecha.getTime() + 86400000;
    for (const [k, m] of montos.entries()) {
      const t = inicio + ((ayer.getTime() - inicio) * (k + 1)) / (montos.length + 1);
      await api('POST', '/abonos', {
        id: randomUUID(),
        creditoId: credito.id,
        monto: (m / 100).toFixed(2),
        formaPago: azar() < 0.15 ? 'TRANSFERENCIA' : 'EFECTIVO',
        fechaHora: new Date(t).toISOString(),
        observacion: 'Dato de prueba',
      });
      abonos++;
    }
    if ((i + 1) % 50 === 0) console.log(`  ${i + 1}/${CREDITOS}`);
  });

  await api('POST', '/creditos/recalcular-mora');
  console.log(`Listo: ${CLIENTES} clientes, ${CREDITOS} créditos y ${abonos} abonos.`);
  console.log(`Perfiles: ${perfiles.alDia} al día, ${perfiles.atrasado} atrasados, ${perfiles.sinPagos} sin pagos, ${perfiles.cancelado} cancelados.`);
}

main().catch((e) => {
  console.error(e.message, e.cause ?? '');
  process.exit(1);
});
