import '../datos/repositorio.dart';
import 'reglas.dart';

class ItemDelDia {
  ItemDelDia(this.vista, this.situacion, this.cobradoHoy);
  final CreditoVista vista;
  final Situacion situacion;

  /// Centavos cobrados hoy a este crédito.
  final int cobradoHoy;

  bool get pagoHoy => cobradoHoy > 0;
  bool get porCobrar => !pagoHoy && !situacion.alDia;
  String get sectorId => vista.sector?.id ?? '';
}

/// Arma la lista del día del cobrador:
/// - día de cobro (o sin día programado): toda la cartera;
/// - día de repaso: solo quienes no pagaron desde el último día de cobro.
/// Orden: sector (según su orden de recorrido), primero los que deben, luego por apellido.
List<ItemDelDia> listaDelDia({
  required List<CreditoVista> cartera,
  required DateTime hoy,
  required List<int> diasCobro,
  required List<int> diasRepaso,
  String busqueda = '',
}) {
  final tipo = tipoDia(hoy, diasCobro, diasRepaso);
  final desdeRepaso = ultimoDiaCobro(hoy, diasCobro);
  final inicioHoy = DateTime.utc(hoy.year, hoy.month, hoy.day, 5);
  final q = busqueda.trim().toLowerCase();

  final items = <ItemDelDia>[];
  for (final v in cartera) {
    if (q.isNotEmpty) {
      final texto = '${v.cliente.nombres} ${v.cliente.apellidos} ${v.cliente.cedula} ${v.credito.numero}'.toLowerCase();
      if (!texto.contains(q)) continue;
    } else if (tipo == TipoDia.repaso && v.pagoDesde(desdeRepaso)) {
      continue;
    }
    final cobrado = v.abonosVigentes.where((a) => !a.fechaHora.toUtc().isBefore(inicioHoy)).fold(0, (t, a) => t + a.monto);
    items.add(ItemDelDia(v, v.situacionAl(hoy), cobrado));
  }

  items.sort((a, b) {
    final sa = a.vista.sector?.orden ?? 999;
    final sb = b.vista.sector?.orden ?? 999;
    if (sa != sb) return sa.compareTo(sb);
    final da = a.porCobrar ? 0 : 1;
    final dbb = b.porCobrar ? 0 : 1;
    if (da != dbb) return da.compareTo(dbb);
    return '${a.vista.cliente.apellidos} ${a.vista.cliente.nombres}'.compareTo('${b.vista.cliente.apellidos} ${b.vista.cliente.nombres}');
  });
  return items;
}

/// Avance de un sector en el día, para que el cobrador elija dónde trabajar.
class ResumenSector {
  ResumenSector({required this.id, required this.nombre});
  final String id;
  final String nombre;
  int total = 0;
  int porCobrar = 0;
  int pagaron = 0;
  int atrasados = 0;
  int cobradoHoy = 0;

  bool get terminado => porCobrar == 0;
}

/// Un resumen por sector, en el orden de recorrido de la lista del día.
List<ResumenSector> resumenPorSector(List<ItemDelDia> items) {
  final sectores = <String, ResumenSector>{};
  for (final i in items) {
    final r = sectores.putIfAbsent(i.sectorId, () => ResumenSector(id: i.sectorId, nombre: i.vista.sector?.nombre ?? 'Sin sector'));
    r.total++;
    if (i.porCobrar) r.porCobrar++;
    if (i.pagoHoy) r.pagaron++;
    if (i.situacion.atrasado > 0 && !i.pagoHoy) r.atrasados++;
    r.cobradoHoy += i.cobradoHoy;
  }
  return sectores.values.toList();
}
