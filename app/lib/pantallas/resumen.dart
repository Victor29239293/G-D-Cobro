import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/base_local.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'comun.dart';
import 'tema.dart';

final _resumenProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(carteraProvider); // se recalcula al cambiar los abonos
  ref.watch(pendientesProvider);
  final repo = await ref.watch(repositorioProvider.future);
  return repo.delDia(hoyEcuador());
});

/// Lo cobrado hoy, para entregar a la secretaría.
class ResumenPantalla extends ConsumerWidget {
  const ResumenPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumen = ref.watch(_resumenProvider);
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Resumen del ${formatoFecha.format(hoyEcuador())}')),
      body: resumen.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EstadoVacio(icono: Icons.error_outline, titulo: 'No se pudo armar el resumen', texto: mensajeError(e)),
        data: (r) {
          final validos = r.abonos.where((a) => !a.anulado && a.estadoSync != EstadoSync.rechazado).toList();
          int suma(String forma) => validos.where((a) => a.formaPago == forma).fold(0, (s, a) => s + a.monto);
          final pendientes = r.abonos.where((a) => a.estadoSync == EstadoSync.pendiente).length;
          final rechazados = r.abonos.where((a) => a.estadoSync == EstadoSync.rechazado).toList();
          final sinPago = r.visitas.where((v) => v.resultado != 'PAGO').length;
          return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Efectivo a entregar', style: tema.textTheme.labelLarge!.copyWith(color: colores.onSurfaceVariant)),
                  Text(dinero(suma('EFECTIVO')), style: tema.textTheme.displaySmall!.merge(cifras).copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _Dato('Transferencias', dinero(suma('TRANSFERENCIA'))),
                  _Dato('Abonos', '${validos.length}'),
                  _Dato('Visitas sin pago', '$sinPago'),
                  if (pendientes > 0) ...[
                    const SizedBox(height: 12),
                    Row(children: [
                      Icon(Icons.cloud_upload_outlined, size: 20, color: context.estado.aviso),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          pendientes == 1 ? '1 abono aún sin subir' : '$pendientes abonos aún sin subir',
                          style: TextStyle(color: context.estado.aviso),
                        ),
                      ),
                    ]),
                  ],
                ]),
              ),
            ),
            if (rechazados.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                color: colores.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    ListTile(
                      leading: Icon(Icons.error_outline, color: colores.onErrorContainer),
                      title: Text('Rechazados por el servidor', style: TextStyle(color: colores.onErrorContainer, fontWeight: FontWeight.w600)),
                      subtitle: Text('Avise a la secretaría.', style: TextStyle(color: colores.onErrorContainer)),
                    ),
                    for (final a in rechazados)
                      ListTile(
                        title: Text('${a.numeroRecibo} · ${dinero(a.monto)}', style: TextStyle(color: colores.onErrorContainer)),
                        subtitle: a.errorSync == null ? null : Text(a.errorSync!, style: TextStyle(color: colores.onErrorContainer)),
                      ),
                  ]),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
              child: Text('Cobros de hoy', style: tema.textTheme.titleMedium),
            ),
            if (validos.isEmpty)
              Text('Todavía no registra cobros hoy.', style: tema.textTheme.bodyMedium!.copyWith(color: colores.onSurfaceVariant))
            else
              Card(
                child: Column(children: [
                  for (final a in validos.reversed)
                    ListTile(
                      title: Text(dinero(a.monto), style: tema.textTheme.titleMedium!.merge(cifras)),
                      subtitle: Text('${a.numeroRecibo} · ${horaEcuador(a.fechaHora)} · ${a.formaPago == 'EFECTIVO' ? 'efectivo' : 'transferencia'}'),
                      trailing: a.estadoSync == EstadoSync.pendiente
                          ? Tooltip(message: 'Pendiente de subir', child: Icon(Icons.cloud_upload_outlined, color: context.estado.aviso))
                          : Tooltip(message: 'Subido', child: Icon(Icons.cloud_done_outlined, color: context.estado.exito)),
                    ),
                ]),
              ),
          ]);
        },
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.titulo, this.valor);
  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Text(titulo, style: tema.textTheme.bodyMedium!.copyWith(color: tema.colorScheme.onSurfaceVariant))),
        Text(valor, style: tema.textTheme.bodyLarge!.merge(cifras)),
      ]),
    );
  }
}
