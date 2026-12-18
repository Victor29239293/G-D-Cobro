import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/base_local.dart';
import '../datos/repositorio.dart';
import '../dominio/problemas.dart';
import '../estado/proveedores.dart';
import 'comun.dart';
import 'tema.dart';

IconData iconoTipoProblema(String tipo) => switch (tipo) {
      'NO_UBICADO' => Icons.location_off_outlined,
      'SE_MUDO' => Icons.local_shipping_outlined,
      'NO_QUIERE_PAGAR' => Icons.money_off_outlined,
      'RECLAMO_SALDO' => Icons.receipt_long_outlined,
      'ARTICULO_DANADO' => Icons.build_outlined,
      _ => Icons.report_problem_outlined,
    };

Color colorEstadoProblema(BuildContext context, String estado) => switch (estado) {
      'ABIERTO' => Theme.of(context).colorScheme.error,
      'EN_PROCESO' => context.estado.aviso,
      _ => context.estado.exito,
    };

/// El cobrador reporta un problema del cliente. Se guarda sin señal y se sube con la sincronización.
Future<void> reportarProblema(BuildContext context, WidgetRef ref, CreditoVista v) async {
  final ubicacionF = ubicacionActual();
  final datos = await showModalBottomSheet<({String tipo, String descripcion})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _FormProblema(),
  );
  if (datos == null || !context.mounted) return;
  try {
    await conEspera(context, 'Guardando reporte…', () async {
      final repo = await ref.read(repositorioProvider.future);
      final ubicacion = await ubicacionF;
      await repo.reportarProblema(
        clienteId: v.cliente.id,
        creditoId: v.credito.id,
        tipo: datos.tipo,
        descripcion: datos.descripcion,
        latitud: ubicacion.lat,
        longitud: ubicacion.lng,
      );
    });
  } catch (e) {
    if (context.mounted) aviso(context, mensajeError(e), error: true);
    return;
  }
  ref.read(sincronizacionProvider.notifier).sincronizar();
  if (context.mounted) aviso(context, 'Problema reportado al supervisor');
}

class _FormProblema extends StatefulWidget {
  const _FormProblema();

  @override
  State<_FormProblema> createState() => _FormProblemaState();
}

class _FormProblemaState extends State<_FormProblema> {
  String? _tipo;
  final _descripcion = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _descripcion.dispose();
    super.dispose();
  }

  void _guardar() {
    final texto = _descripcion.text.trim();
    if (_tipo == null) return setState(() => _error = 'Elija qué tipo de problema es');
    if (texto.length < 3) return setState(() => _error = 'Cuente brevemente qué pasa');
    Navigator.pop(context, (tipo: _tipo!, descripcion: texto));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Reportar problema', style: tema.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('El supervisor lo verá y podrá ir a resolverlo.', style: tema.textTheme.bodyMedium!.copyWith(color: tema.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in tiposProblema.entries)
            ChoiceChip(
              avatar: Icon(iconoTipoProblema(e.key), size: 18),
              label: Text(e.value),
              selected: _tipo == e.key,
              onSelected: (_) => setState(() {
                _tipo = e.key;
                _error = null;
              }),
            ),
        ]),
        const SizedBox(height: 16),
        TextField(
          controller: _descripcion,
          minLines: 3,
          maxLines: 6,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: '¿Qué pasa?',
            hintText: 'Ej.: la casa está cerrada y los vecinos dicen que se mudó',
            alignLabelWithHint: true,
            errorText: _error,
          ),
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.my_location, size: 16, color: tema.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text('Se guarda su ubicación actual para que el supervisor llegue al lugar.',
                style: tema.textTheme.bodySmall!.copyWith(color: tema.colorScheme.onSurfaceVariant)),
          ),
        ]),
        const SizedBox(height: 20),
        FilledButton.icon(onPressed: _guardar, icon: const Icon(Icons.send_outlined), label: const Text('Enviar reporte')),
      ]),
    );
  }
}

final _problemasClienteProvider = StreamProvider.family<List<Problema>, String>((ref, clienteId) async* {
  final repo = await ref.watch(repositorioProvider.future);
  yield* repo.observarProblemas(clienteId);
});

/// Problemas reportados sobre el cliente, con lo que respondió el supervisor.
class ProblemasDelCliente extends ConsumerWidget {
  const ProblemasDelCliente({super.key, required this.clienteId});
  final String clienteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(_problemasClienteProvider(clienteId)).value ?? const [];
    if (lista.isEmpty) return const SizedBox.shrink();
    final tema = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
        child: Text('Problemas reportados', style: tema.textTheme.titleMedium),
      ),
      Card(
        child: Column(children: [
          for (final p in lista)
            ListTile(
              leading: Icon(iconoTipoProblema(p.tipo), color: colorEstadoProblema(context, p.estado)),
              title: Text(textoTipoProblema(p.tipo)),
              subtitle: Text([
                p.descripcion,
                if (p.resolucion != null) 'Supervisor: ${p.resolucion}',
                if (p.estadoSync == EstadoSync.pendiente) 'Pendiente de subir · ${horaEcuador(p.fechaHora)}',
                if (p.estadoSync == EstadoSync.rechazado) 'Rechazado: ${p.errorSync ?? ''}',
                if (p.estadoSync == EstadoSync.sincronizado) horaEcuador(p.fechaHora),
              ].join('\n')),
              isThreeLine: true,
              trailing: Etiqueta(textoEstadoProblema(p.estado), color: colorEstadoProblema(context, p.estado)),
            ),
        ]),
      ),
    ]);
  }
}
