import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../dominio/lista_del_dia.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'cartilla.dart';
import 'comun.dart';
import 'resumen.dart';

class InicioPantalla extends ConsumerStatefulWidget {
  const InicioPantalla({super.key});

  @override
  ConsumerState<InicioPantalla> createState() => _InicioPantallaState();
}

class _InicioPantallaState extends ConsumerState<InicioPantalla> with WidgetsBindingObserver {
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sincronizar(silencioso: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.resumed) _sincronizar(silencioso: true);
  }

  Future<void> _sincronizar({bool silencioso = false}) async {
    final r = await ref.read(sincronizacionProvider.notifier).sincronizar();
    if (!mounted || r == null) return;
    if (!r.ok && !silencioso) aviso(context, 'No se pudo sincronizar: ${r.error}', error: true);
    if (r.ok && !silencioso) aviso(context, r.subidos > 0 ? 'Sincronizado: ${r.subidos} registros subidos' : 'Ruta actualizada');
    if (r.rechazados > 0) aviso(context, '${r.rechazados} registros fueron rechazados por el servidor. Revise el resumen del día.', error: true);
  }

  Future<void> _salir() async {
    final pendientes = ref.read(pendientesProvider).value ?? 0;
    if (pendientes > 0) {
      aviso(context, 'Hay $pendientes registros sin subir. Sincronice antes de salir.', error: true);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('Se borrarán los datos de la ruta de este teléfono.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Salir')),
        ],
      ),
    );
    if (ok == true) await ref.read(sesionProvider.notifier).salir();
  }

  @override
  Widget build(BuildContext context) {
    final cartera = ref.watch(carteraProvider);
    final ruta = ref.watch(rutaProvider).value;
    final pendientes = ref.watch(pendientesProvider).value ?? 0;
    final sync = ref.watch(sincronizacionProvider);
    final hoy = hoyEcuador();
    final tipo = ruta == null ? TipoDia.libre : tipoDia(hoy, ruta.diasCobro, ruta.diasRepaso);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ruta?.nombre ?? 'Mi ruta'),
            Text(
              switch (tipo) {
                TipoDia.cobro => 'Día de cobro',
                TipoDia.repaso => 'Día de repaso: solo quienes no pagaron',
                TipoDia.libre => 'Día sin cobro programado',
              },
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sincronizar',
            onPressed: sync.enCurso ? null : () => _sincronizar(),
            icon: sync.enCurso
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Badge(isLabelVisible: pendientes > 0, label: Text('$pendientes'), child: const Icon(Icons.sync)),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'resumen') Navigator.push(context, MaterialPageRoute(builder: (_) => const ResumenPantalla()));
              if (v == 'salir') _salir();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'resumen', child: Text('Resumen del día')),
              PopupMenuItem(value: 'salir', child: Text('Cerrar sesión')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (sync.ultimo?.ok == false)
            MaterialBanner(
              content: Text('Sin conexión. Los cobros se guardan en el teléfono y se suben solos al volver la señal. '
                  '${ruta?.ultimaBajada != null ? 'Ruta actualizada el ${horaEcuador(ruta!.ultimaBajada!)}.' : ''}'),
              actions: [TextButton(onPressed: () => _sincronizar(), child: const Text('Reintentar'))],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar por nombre, cédula o N.º de crédito', isDense: true),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
          ),
          Expanded(
            child: cartera.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (lista) {
                final items = listaDelDia(
                  cartera: lista,
                  hoy: hoy,
                  diasCobro: ruta?.diasCobro ?? const [],
                  diasRepaso: ruta?.diasRepaso ?? const [],
                  busqueda: _busqueda,
                );
                if (items.isEmpty) {
                  return Center(
                    child: Text(lista.isEmpty ? 'No hay créditos descargados. Sincronice con señal.' : 'Nadie pendiente en la lista.'),
                  );
                }
                final porCobrar = items.where((i) => !i.pagoHoy && !i.situacion.alDia).length;
                return RefreshIndicator(
                  onRefresh: () => _sincronizar(),
                  child: ListView.builder(
                    itemCount: items.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          child: Text('${items.length} clientes · $porCobrar por cobrar', style: Theme.of(context).textTheme.labelMedium),
                        );
                      }
                      final item = items[i - 1];
                      final anterior = i > 1 ? items[i - 2] : null;
                      final sector = item.vista.sector?.nombre ?? 'Sin sector';
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (anterior == null || anterior.vista.sector?.id != item.vista.sector?.id)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                              child: Text(sector, style: Theme.of(context).textTheme.titleSmall),
                            ),
                          _TarjetaCliente(item: item),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaCliente extends StatelessWidget {
  const _TarjetaCliente({required this.item});
  final ItemDelDia item;

  @override
  Widget build(BuildContext context) {
    final v = item.vista;
    final s = item.situacion;
    final colores = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CartillaPantalla(creditoId: v.credito.id))),
        title: Text('${v.cliente.apellidos} ${v.cliente.nombres}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(v.cliente.direccion, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 4, children: [
              Etiqueta('N.º ${v.credito.numero}', color: colores.outline),
              Etiqueta('${textoFrecuencia(v.frecuencia)} ${dinero(v.porVisita)}'),
              if (item.pagoHoy) Etiqueta('Pagó hoy', color: Colors.green.shade700),
              if (s.atrasado > 0) Etiqueta('Atrasado ${dinero(s.atrasado)}', color: colores.error),
              if (!item.pagoHoy && s.faltaMesActual > 0) Etiqueta('Falta del mes ${dinero(s.faltaMesActual)}', color: Colors.orange.shade800),
              if (s.alDia) Etiqueta('Al día', color: Colors.green.shade700),
            ]),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(dinero(v.credito.saldo), style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('saldo', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}
