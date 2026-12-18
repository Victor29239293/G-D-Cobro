/// Tipos de problema que el cobrador puede reportar (mismos valores que la API).
const tiposProblema = {
  'NO_UBICADO': 'No se ubica al cliente',
  'SE_MUDO': 'Se mudó',
  'NO_QUIERE_PAGAR': 'No quiere pagar',
  'RECLAMO_SALDO': 'Reclama el saldo',
  'ARTICULO_DANADO': 'Artículo dañado',
  'OTRO': 'Otro',
};

String textoTipoProblema(String tipo) => tiposProblema[tipo] ?? tipo;

const estadosProblema = ['ABIERTO', 'EN_PROCESO', 'RESUELTO'];

String textoEstadoProblema(String estado) => switch (estado) {
      'ABIERTO' => 'Abierto',
      'EN_PROCESO' => 'En camino',
      'RESUELTO' => 'Resuelto',
      _ => estado,
    };
