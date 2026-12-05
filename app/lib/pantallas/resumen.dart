import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/base_local.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'comun.dart';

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
    return Scaffold(
      appBar: AppBar(title: Text('Resumen del ${formatoFecha.format(hoyEcuador())}')),
      body: resumen.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (r) {
          final validos = r.abonos.where((a) => !a.anulado && a.estadoSync != EstadoSync.rechazado).toList();
          int suma(String forma) => validos.where((a) => a.formaPago == forma).fold(0, (s, a) => s + a.monto);
          final pendientes = r.abonos.where((a) => a.estadoSync == EstadoSync.pendiente).length;
          final rechazados = r.abonos.where((a) => a.estadoSync == EstadoSync.rechazado).toList();
          final sinPago = r.visitas.where((v) => v.resultado != 'PAGO').length;
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Efectivo a entregar', style: Theme.of(context).textTheme.labelLarge),
                  Text(dinero(suma('EFECTIVO')), style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 8),
                  Text('Transferencias: ${dinero(suma('TRANSFERENCIA'))}'),
                  Text('Abonos: ${validos.length} · Visitas sin pago: $sinPago'),
                  if (pendientes > 0) Text('$pendientes abonos aún sin subir', style: const TextStyle(color: Colors.orange)),
                ]),
              ),
            ),
            if (rechazados.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Rechazados por el servidor (avise a la secretaría)', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ...rechazados.map((a) => ListTile(title: Text('${a.numeroRecibo} · ${dinero(a.monto)}'), subtitle: Text(a.errorSync ?? ''))),
            ],
            const SizedBox(height: 8),
            ...validos.reversed.map((a) => ListTile(
                  dense: true,
                  title: Text('${a.numeroRecibo} · ${dinero(a.monto)}'),
                  subtitle: Text('${horaEcuador(a.fechaHora)} · ${a.formaPago == 'EFECTIVO' ? 'efectivo' : 'transferencia'}'),
                  trailing: Icon(a.estadoSync == EstadoSync.pendiente ? Icons.cloud_upload_outlined : Icons.check, size: 18),
                )),
          ]);
        },
      ),
    );
  }
}
