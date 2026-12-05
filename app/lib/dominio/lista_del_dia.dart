import '../datos/repositorio.dart';
import 'reglas.dart';

class ItemDelDia {
  ItemDelDia(this.vista, this.situacion, this.pagoHoy);
  final CreditoVista vista;
  final Situacion situacion;
  final bool pagoHoy;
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
  final q = busqueda.trim().toLowerCase();

  final items = <ItemDelDia>[];
  for (final v in cartera) {
    if (q.isNotEmpty) {
      final texto = '${v.cliente.nombres} ${v.cliente.apellidos} ${v.cliente.cedula} ${v.credito.numero}'.toLowerCase();
      if (!texto.contains(q)) continue;
    } else if (tipo == TipoDia.repaso && v.pagoDesde(desdeRepaso)) {
      continue;
    }
    items.add(ItemDelDia(v, v.situacionAl(hoy), v.pagoDesde(hoy)));
  }

  items.sort((a, b) {
    final sa = a.vista.sector?.orden ?? 999;
    final sb = b.vista.sector?.orden ?? 999;
    if (sa != sb) return sa.compareTo(sb);
    final da = a.situacion.alDia || a.pagoHoy ? 1 : 0;
    final dbb = b.situacion.alDia || b.pagoHoy ? 1 : 0;
    if (da != dbb) return da.compareTo(dbb);
    return '${a.vista.cliente.apellidos} ${a.vista.cliente.nombres}'.compareTo('${b.vista.cliente.apellidos} ${b.vista.cliente.nombres}');
  });
  return items;
}
