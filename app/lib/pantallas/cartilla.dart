import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/base_local.dart';
import '../datos/repositorio.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'comun.dart';
import 'recibo.dart';

class CartillaPantalla extends ConsumerWidget {
  const CartillaPantalla({super.key, required this.creditoId});
  final String creditoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartera = ref.watch(carteraProvider).value ?? const [];
    final v = cartera.where((c) => c.credito.id == creditoId).firstOrNull;
    if (v == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Este crédito ya no está en su ruta.')));
    }
    final hoy = hoyEcuador();
    final s = v.situacionAl(hoy);
    final estilo = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Crédito N.º ${v.credito.numero}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('${v.cliente.nombres} ${v.cliente.apellidos}', style: estilo.titleLarge),
          Text('Cédula ${v.cliente.cedula}'),
          Text(v.cliente.direccion),
          if (v.cliente.referencia != null) Text(v.cliente.referencia!, style: estilo.bodySmall),
          if (v.cliente.telefono != null) Text('Tel. ${v.cliente.telefono}'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v.credito.articulos, style: estilo.bodyMedium),
                const Divider(),
                _Fila('Plan', '${v.credito.plazo} × ${dinero(v.credito.cuotaMensual)}'),
                _Fila('Frecuencia', '${textoFrecuencia(v.frecuencia)} (${dinero(v.porVisita)} por visita)'),
                _Fila('Saldo', dinero(v.credito.saldo), negrita: true),
                _Fila('Falta este mes', dinero(s.faltaMesActual)),
                _Fila('Atrasado', dinero(s.atrasado), color: s.atrasado > 0 ? Theme.of(context).colorScheme.error : null),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _registrarAbono(context, ref, v),
                icon: const Icon(Icons.payments),
                label: const Text('Registrar abono'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _registrarVisita(context, ref, v),
                icon: const Icon(Icons.event_busy),
                label: const Text('Visita sin pago'),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Text('Abonos', style: estilo.titleMedium),
          if (v.abonos.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('Sin abonos')),
          ...v.abonos.reversed.map((a) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  switch (a.estadoSync) {
                    EstadoSync.pendiente => Icons.cloud_upload_outlined,
                    EstadoSync.rechazado => Icons.error_outline,
                    EstadoSync.sincronizado => a.anulado ? Icons.block : Icons.check_circle_outline,
                  },
                  color: a.estadoSync == EstadoSync.rechazado || a.anulado ? Theme.of(context).colorScheme.error : null,
                ),
                title: Text('${dinero(a.monto)} · ${a.numeroRecibo}', style: TextStyle(decoration: a.anulado ? TextDecoration.lineThrough : null)),
                subtitle: Text([
                  horaEcuador(a.fechaHora),
                  if (a.estadoSync == EstadoSync.pendiente) 'pendiente de subir',
                  if (a.anulado) 'anulado',
                  if (a.errorSync != null) a.errorSync!,
                ].join(' · ')),
              )),
          const SizedBox(height: 16),
          Text('Cuotas', style: estilo.titleMedium),
          ...v.cuotas.map((c) {
            final vencida = c.pagado < c.valor && c.vence.isBefore(hoy);
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text('Cuota ${c.numero} · vence ${formatoFecha.format(c.vence)}'),
              trailing: Text(
                c.pagado >= c.valor ? 'Pagada' : '${dinero(c.pagado)} / ${dinero(c.valor)}',
                style: TextStyle(color: vencida ? Theme.of(context).colorScheme.error : null),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _registrarAbono(BuildContext context, WidgetRef ref, CreditoVista v) async {
    final resultado = await showModalBottomSheet<_DatosAbono>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormAbono(vista: v),
    );
    if (resultado == null || !context.mounted) return;
    final repo = await ref.read(repositorioProvider.future);
    final ubicacion = await ubicacionActual();
    final Abono abono;
    try {
      abono = await repo.registrarAbono(
        creditoId: v.credito.id,
        monto: resultado.monto,
        formaPago: resultado.formaPago,
        observacion: resultado.observacion,
        latitud: ubicacion.lat,
        longitud: ubicacion.lng,
      );
      await repo.registrarVisita(
        clienteId: v.cliente.id,
        creditoId: v.credito.id,
        resultado: 'PAGO',
        latitud: ubicacion.lat,
        longitud: ubicacion.lng,
        abonoId: abono.id,
      );
    } catch (e) {
      if (context.mounted) aviso(context, '$e', error: true);
      return;
    }
    // Intenta subirlo ya; si no hay señal queda en la cola.
    ref.read(sincronizacionProvider.notifier).sincronizar();
    if (!context.mounted) return;
    final cobrador = ref.read(sesionProvider).value?.nombre ?? '';
    final texto = textoRecibo(abono: abono, vista: v, saldo: v.credito.saldo - abono.monto, cobrador: cobrador);
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Recibo ${abono.numeroRecibo}'),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: texto));
              Navigator.pop(c);
            },
            child: const Text('Copiar'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await enviarPorWhatsapp(texto, v.cliente.telefono);
              if (c.mounted) Navigator.pop(c);
            },
            icon: const Icon(Icons.send),
            label: const Text('WhatsApp'),
          ),
        ],
      ),
    );
  }

  Future<void> _registrarVisita(BuildContext context, WidgetRef ref, CreditoVista v) async {
    final datos = await showModalBottomSheet<_DatosVisita>(context: context, isScrollControlled: true, builder: (_) => const _FormVisita());
    if (datos == null || !context.mounted) return;
    final repo = await ref.read(repositorioProvider.future);
    final ubicacion = await ubicacionActual();
    await repo.registrarVisita(
      clienteId: v.cliente.id,
      creditoId: v.credito.id,
      resultado: datos.resultado,
      fechaPromesa: datos.fechaPromesa,
      observacion: datos.observacion,
      latitud: ubicacion.lat,
      longitud: ubicacion.lng,
    );
    ref.read(sincronizacionProvider.notifier).sincronizar();
    if (context.mounted) aviso(context, 'Visita registrada');
  }
}

class _Fila extends StatelessWidget {
  const _Fila(this.titulo, this.valor, {this.negrita = false, this.color});
  final String titulo;
  final String valor;
  final bool negrita;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Expanded(child: Text(titulo)),
          Text(valor, style: TextStyle(fontWeight: negrita ? FontWeight.w700 : null, color: color)),
        ]),
      );
}

class _DatosAbono {
  _DatosAbono(this.monto, this.formaPago, this.observacion);
  final int monto;
  final String formaPago;
  final String? observacion;
}

class _FormAbono extends StatefulWidget {
  const _FormAbono({required this.vista});
  final CreditoVista vista;

  @override
  State<_FormAbono> createState() => _FormAbonoState();
}

class _FormAbonoState extends State<_FormAbono> {
  late final _monto = TextEditingController(text: aDecimal(_sugerido()));
  final _observacion = TextEditingController();
  String _forma = 'EFECTIVO';
  String? _error;

  int _sugerido() {
    final v = widget.vista;
    final porVisita = v.porVisita;
    return porVisita < v.credito.saldo ? porVisita : v.credito.saldo;
  }

  void _guardar() {
    final int monto;
    try {
      monto = aCentavos(_monto.text);
    } catch (_) {
      setState(() => _error = 'Monto inválido');
      return;
    }
    if (monto <= 0) return setState(() => _error = 'El monto debe ser mayor a 0');
    if (monto > widget.vista.credito.saldo) return setState(() => _error = 'Supera el saldo (${dinero(widget.vista.credito.saldo)})');
    Navigator.pop(context, _DatosAbono(monto, _forma, _observacion.text.trim().isEmpty ? null : _observacion.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.vista.situacionAl(hoyEcuador());
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Registrar abono', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('Por visita ${dinero(widget.vista.porVisita)} · para estar al día ${dinero(s.total)}'),
        const SizedBox(height: 12),
        TextField(
          controller: _monto,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Monto', prefixText: '\$ ', errorText: _error),
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'EFECTIVO', label: Text('Efectivo')),
            ButtonSegment(value: 'TRANSFERENCIA', label: Text('Transferencia')),
          ],
          selected: {_forma},
          onSelectionChanged: (s) => setState(() => _forma = s.first),
        ),
        const SizedBox(height: 12),
        TextField(controller: _observacion, decoration: const InputDecoration(labelText: 'Observación (opcional)')),
        const SizedBox(height: 16),
        FilledButton(onPressed: _guardar, child: const Padding(padding: EdgeInsets.all(12), child: Text('Guardar abono'))),
      ]),
    );
  }
}

class _DatosVisita {
  _DatosVisita(this.resultado, this.fechaPromesa, this.observacion);
  final String resultado;
  final DateTime? fechaPromesa;
  final String? observacion;
}

class _FormVisita extends StatefulWidget {
  const _FormVisita();

  @override
  State<_FormVisita> createState() => _FormVisitaState();
}

class _FormVisitaState extends State<_FormVisita> {
  static const _resultados = {
    'NO_ESTABA': 'No estaba',
    'PROMESA_PAGO': 'Promete pagar',
    'SIN_DINERO': 'No tiene dinero',
    'OTRO': 'Otro',
  };
  String _resultado = 'NO_ESTABA';
  DateTime? _promesa;
  final _observacion = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Visita sin pago', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _resultados.entries
              .map((e) => ChoiceChip(label: Text(e.value), selected: _resultado == e.key, onSelected: (_) => setState(() => _resultado = e.key)))
              .toList(),
        ),
        if (_resultado == 'PROMESA_PAGO')
          TextButton.icon(
            icon: const Icon(Icons.event),
            label: Text(_promesa == null ? 'Elegir fecha de pago' : 'Pagará el ${formatoFecha.format(_promesa!)}'),
            onPressed: () async {
              final hoy = hoyEcuador();
              final f = await showDatePicker(context: context, firstDate: hoy, lastDate: hoy.add(const Duration(days: 60)), initialDate: hoy);
              if (f != null) setState(() => _promesa = DateTime.utc(f.year, f.month, f.day));
            },
          ),
        TextField(controller: _observacion, decoration: const InputDecoration(labelText: 'Observación')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _DatosVisita(_resultado, _promesa, _observacion.text.trim().isEmpty ? null : _observacion.text.trim()),
          ),
          child: const Padding(padding: EdgeInsets.all(12), child: Text('Guardar visita')),
        ),
      ]),
    );
  }
}
