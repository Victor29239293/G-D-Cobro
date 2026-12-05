/// Reglas de negocio del cobro, iguales a las de la API (api/src/dominio).
/// El dinero se maneja en centavos (int) para no perder precisión.
library;

enum Frecuencia { semanal, quincenal, mensual }

Frecuencia frecuenciaDesdeApi(String valor) =>
    Frecuencia.values.firstWhere((f) => f.name == valor.toLowerCase(), orElse: () => Frecuencia.mensual);

String textoFrecuencia(Frecuencia f) => switch (f) {
      Frecuencia.semanal => 'Semanal',
      Frecuencia.quincenal => 'Quincenal',
      Frecuencia.mensual => 'Mensual',
    };

/// "40.00" -> 4000
int aCentavos(Object? valor) {
  if (valor == null) return 0;
  if (valor is int) return valor * 100;
  if (valor is double) return (valor * 100).round();
  final texto = valor.toString().trim().replaceAll(',', '.');
  final negativo = texto.startsWith('-');
  final partes = texto.replaceFirst('-', '').split('.');
  final entero = int.parse(partes[0].isEmpty ? '0' : partes[0]);
  final dec = partes.length > 1 ? int.parse(partes[1].padRight(2, '0').substring(0, 2)) : 0;
  final c = entero * 100 + dec;
  return negativo ? -c : c;
}

/// 4000 -> "40.00"
String aDecimal(int centavos) {
  final signo = centavos < 0 ? '-' : '';
  final abs = centavos.abs();
  return '$signo${abs ~/ 100}.${(abs % 100).toString().padLeft(2, '0')}';
}

/// 4000 -> "$40,00"
String dinero(int centavos) => '\$${aDecimal(centavos).replaceAll('.', ',')}';

/// Valor sugerido por visita: cuota ÷ 4 semanal, ÷ 2 quincenal, completa mensual.
int valorPorVisita(int cuotaMensual, Frecuencia f) {
  final divisor = switch (f) {
    Frecuencia.semanal => 4,
    Frecuencia.quincenal => 2,
    Frecuencia.mensual => 1,
  };
  return (cuotaMensual / divisor).ceil();
}

class CuotaEstado {
  const CuotaEstado({required this.id, required this.numero, required this.vence, required this.valor, required this.pagado});
  final String id;
  final int numero;
  final DateTime vence; // fecha sin hora (UTC)
  final int valor;
  final int pagado;

  int get falta => (valor - pagado).clamp(0, valor);
}

DateTime soloFecha(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// Hoy en Ecuador (UTC-5), como fecha sin hora.
DateTime hoyEcuador([DateTime? ahora]) => soloFecha((ahora ?? DateTime.now()).toUtc().subtract(const Duration(hours: 5)));

class Aplicacion {
  const Aplicacion(this.cuotaId, this.monto);
  final String cuotaId;
  final int monto;
}

/// Reparte un abono entre las cuotas, la más antigua primero.
List<Aplicacion> aplicarAbono(List<CuotaEstado> cuotas, int monto) {
  if (monto <= 0) throw ArgumentError('El monto debe ser mayor a 0');
  final pendiente = cuotas.fold<int>(0, (s, c) => s + c.falta);
  if (monto > pendiente) throw ArgumentError('El abono supera el saldo (${dinero(pendiente)})');
  final ordenadas = [...cuotas]..sort((a, b) => a.numero.compareTo(b.numero));
  final res = <Aplicacion>[];
  var restante = monto;
  for (final c in ordenadas) {
    if (restante == 0) break;
    if (c.falta == 0) continue;
    final aplicado = restante < c.falta ? restante : c.falta;
    res.add(Aplicacion(c.id, aplicado));
    restante -= aplicado;
  }
  return res;
}

class Situacion {
  const Situacion({required this.atrasado, required this.faltaMesActual});
  final int atrasado;
  final int faltaMesActual;
  int get total => atrasado + faltaMesActual;
  bool get alDia => total == 0;
}

/// Lo atrasado (meses ya cerrados sin completar) y lo que falta del mes en curso.
Situacion situacion(List<CuotaEstado> cuotas, DateTime hoy) {
  final dia = soloFecha(hoy);
  final ordenadas = [...cuotas]..sort((a, b) => a.vence.compareTo(b.vence));
  var atrasado = 0;
  var faltaMes = 0;
  CuotaEstado? actual;
  for (final c in ordenadas) {
    if (!c.vence.isBefore(dia)) {
      actual = c;
      break;
    }
  }
  for (final c in ordenadas) {
    if (c.vence.isBefore(dia)) {
      atrasado += c.falta;
    } else if (identical(c, actual)) {
      faltaMes = c.falta;
    }
  }
  return Situacion(atrasado: atrasado, faltaMesActual: faltaMes);
}

enum TipoDia { cobro, repaso, libre }

/// Días ISO: 1 = lunes ... 7 = domingo (DateTime.weekday ya usa ese formato).
TipoDia tipoDia(DateTime hoy, List<int> diasCobro, List<int> diasRepaso) {
  if (diasCobro.contains(hoy.weekday)) return TipoDia.cobro;
  if (diasRepaso.contains(hoy.weekday)) return TipoDia.repaso;
  return TipoDia.libre;
}

/// Último día de cobro antes de hoy (para el repaso: quienes no pagaron desde entonces).
DateTime ultimoDiaCobro(DateTime hoy, List<int> diasCobro) {
  for (var i = 1; i <= 7; i++) {
    final d = soloFecha(hoy).subtract(Duration(days: i));
    if (diasCobro.contains(d.weekday)) return d;
  }
  return soloFecha(hoy).subtract(const Duration(days: 7));
}

/// Número de recibo: prefijo del cobrador + correlativo, ej. "R1-125".
String numeroRecibo(String prefijo, int correlativo) => '$prefijo-$correlativo';

/// 0991234567 -> 593991234567 (para abrir WhatsApp).
String? telefonoWhatsapp(String? telefono) {
  if (telefono == null) return null;
  final digitos = telefono.replaceAll(RegExp(r'\D'), '');
  if (digitos.length == 10 && digitos.startsWith('09')) return '593${digitos.substring(1)}';
  if (digitos.length == 12 && digitos.startsWith('593')) return digitos;
  return null;
}
