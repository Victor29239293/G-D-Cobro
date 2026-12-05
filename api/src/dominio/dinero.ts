/**
 * Dinero en centavos (enteros) para no perder precisión con flotantes.
 * En la base se guarda como numeric(12,2); aquí se convierte a centavos.
 */
export type Centavos = number;

export function aCentavos(
  valor: string | number | { toString(): string },
): Centavos {
  const texto = typeof valor === 'number' ? valor.toFixed(2) : valor.toString();
  const negativo = texto.trim().startsWith('-');
  const [entero, decimales = ''] = texto.trim().replace('-', '').split('.');
  if (
    !/^\d+$/.test(entero) ||
    !/^\d*$/.test(decimales) ||
    decimales.length > 2
  ) {
    throw new Error(`Valor monetario inválido: ${texto}`);
  }
  const centavos = Number(entero) * 100 + Number(decimales.padEnd(2, '0'));
  return negativo ? -centavos : centavos;
}

export function aDecimal(centavos: Centavos): string {
  const signo = centavos < 0 ? '-' : '';
  const abs = Math.abs(centavos);
  return `${signo}${Math.floor(abs / 100)}.${String(abs % 100).padStart(2, '0')}`;
}
