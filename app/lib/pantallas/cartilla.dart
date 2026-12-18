import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../datos/base_local.dart';
import '../datos/repositorio.dart';
import '../dominio/reglas.dart';
import '../estado/proveedores.dart';
import 'cartilla_digital.dart';
import 'comun.dart';
import 'problemas.dart';
import 'recibo.dart';
import 'tema.dart';

class CartillaPantalla extends ConsumerWidget {
  const CartillaPantalla({super.key, required this.creditoId});
  final String creditoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartera = ref.watch(carteraProvider).value ?? const [];
    final v = cartera.where((c) => c.credito.id == creditoId).firstOrNull;
    if (v == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EstadoVacio(
          icono: Icons.inventory_2_outlined,
          titulo: 'Este crédito ya no está en su ruta',
          texto: 'Puede que se haya cancelado o pasado a otro cobrador.',
        ),
      );
    }
    final hoy = hoyEcuador();
    final s = v.situacionAl(hoy);
    final tema = Theme.of(context);
    final estilo = tema.textTheme;
    final colores = tema.colorScheme;
    final estado = context.estado;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${v.cliente.nombres} ${v.cliente.apellidos}', overflow: TextOverflow.ellipsis),
          Text('Crédito N.º ${v.credito.numero}', style: estilo.bodySmall!.copyWith(color: colores.onSurfaceVariant)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Reportar problema',
            icon: const Icon(Icons.report_problem_outlined),
            onPressed: () => reportarProblema(context, ref, v),
          ),
          IconButton(
            tooltip: 'Enviar cartilla al cliente',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CartillaDigitalPantalla(vista: v))),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            Expanded(
              flex: 2,
              child: OutlinedButton(onPressed: () => _registrarVisita(context, ref, v), child: const Text('Visita sin pago', textAlign: TextAlign.center)),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: FilledButton.icon(
                onPressed: v.credito.saldo > 0 ? () => _registrarAbono(context, ref, v) : null,
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Registrar abono'),
              ),
            ),
          ]),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Situación primero: es lo que decide cuánto cobrar.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (s.alDia)
                  Row(children: [
                    Icon(Icons.check_circle, color: estado.exito),
                    const SizedBox(width: 8),
                    Text('Al día', style: estilo.titleLarge!.copyWith(color: estado.exito, fontWeight: FontWeight.w700)),
                  ])
                else ...[
                  Text('Para quedar al día', style: estilo.labelLarge!.copyWith(color: colores.onSurfaceVariant)),
                  Text(
                    dinero(s.total),
                    style: estilo.headlineMedium!.merge(cifras).copyWith(
                          color: s.atrasado > 0 ? colores.error : colores.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
                const SizedBox(height: 12),
                _Fila('Atrasado', dinero(s.atrasado), color: s.atrasado > 0 ? colores.error : null),
                _Fila('Falta este mes', dinero(s.faltaMesActual)),
                _Fila('Por visita', '${dinero(v.porVisita)} · ${textoFrecuencia(v.frecuencia).toLowerCase()}'),
                const Divider(height: 24),
                _Fila('Saldo', dinero(v.credito.saldo), negrita: true),
                _Fila('Plan', '${v.credito.plazo} × ${dinero(v.credito.cuotaMensual)}'),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.shopping_bag_outlined),
                title: Text(v.credito.articulos),
                subtitle: const Text('Artículos'),
              ),
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: Text(v.cliente.direccion),
                subtitle: v.cliente.referencia == null ? null : Text(v.cliente.referencia!),
              ),
              ListTile(leading: const Icon(Icons.badge_outlined), title: Text(v.cliente.cedula), subtitle: const Text('Cédula')),
              if (v.cliente.telefono != null)
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(v.cliente.telefono!),
                  subtitle: const Text('Tocar para llamar'),
                  onTap: () => launchUrl(Uri(scheme: 'tel', path: v.cliente.telefono!.replaceAll(RegExp(r'[^\d+]'), ''))),
                ),
            ]),
          ),
          ProblemasDelCliente(clienteId: v.cliente.id),
          _Titulo('Abonos'),
          if (v.abonos.isEmpty)
            Text('Todavía no tiene abonos.', style: estilo.bodyMedium!.copyWith(color: colores.onSurfaceVariant))
          else
            Card(
              child: Column(children: [
                for (final a in v.abonos.reversed)
                  ListTile(
                    leading: Icon(
                      switch (a.estadoSync) {
                        EstadoSync.pendiente => Icons.cloud_upload_outlined,
                        EstadoSync.rechazado => Icons.error_outline,
                        EstadoSync.sincronizado => a.anulado ? Icons.block : Icons.check_circle_outline,
                      },
                      color: switch (a.estadoSync) {
                        EstadoSync.rechazado => colores.error,
                        EstadoSync.pendiente => estado.aviso,
                        EstadoSync.sincronizado => a.anulado ? colores.error : estado.exito,
                      },
                    ),
                    title: Text(
                      dinero(a.monto),
                      style: estilo.titleMedium!.merge(cifras).copyWith(decoration: a.anulado ? TextDecoration.lineThrough : null),
                    ),
                    subtitle: Text([
                      '${a.numeroRecibo} · ${horaEcuador(a.fechaHora)}',
                      if (a.estadoSync == EstadoSync.pendiente) 'Pendiente de subir',
                      if (a.anulado) 'Anulado',
                      if (a.errorSync != null) a.errorSync!,
                    ].join('\n')),
                    isThreeLine: a.estadoSync == EstadoSync.pendiente || a.anulado || a.errorSync != null,
                  ),
              ]),
            ),
          _Titulo('Cuotas'),
          Card(
            child: Column(children: [
              for (final c in v.cuotas)
                ListTile(
                  dense: true,
                  leading: Icon(
                    c.pagado >= c.valor
                        ? Icons.check_circle
                        : c.vence.isBefore(hoy)
                            ? Icons.error_outline
                            : Icons.radio_button_unchecked,
                    color: c.pagado >= c.valor
                        ? estado.exito
                        : c.vence.isBefore(hoy)
                            ? colores.error
                            : colores.outline,
                  ),
                  title: Text('Cuota ${c.numero}'),
                  subtitle: Text('Vence ${formatoFecha.format(c.vence)}'),
                  trailing: Text(
                    c.pagado >= c.valor ? 'Pagada' : '${dinero(c.pagado)} / ${dinero(c.valor)}',
                    style: estilo.bodyMedium!.merge(cifras).copyWith(
                          color: c.pagado < c.valor && c.vence.isBefore(hoy) ? colores.error : null,
                        ),
                  ),
                ),
            ]),
          ),
        ],
      ),
    );
  }

  Future<void> _registrarAbono(BuildContext context, WidgetRef ref, CreditoVista v) async {
    // La ubicación se pide mientras el cobrador llena el formulario, para no hacerlo esperar al guardar.
    final ubicacionF = ubicacionActual();
    final resultado = await showModalBottomSheet<_DatosAbono>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FormAbono(vista: v),
    );
    if (resultado == null || !context.mounted) return;
    final Abono abono;
    try {
      abono = await conEspera(context, 'Guardando abono…', () async {
        final repo = await ref.read(repositorioProvider.future);
        final ubicacion = await ubicacionF;
        final nuevo = await repo.registrarAbono(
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
          abonoId: nuevo.id,
        );
        return nuevo;
      });
    } catch (e) {
      if (context.mounted) aviso(context, mensajeError(e), error: true);
      return;
    }
    // Intenta subirlo ya; si no hay señal queda en la cola.
    ref.read(sincronizacionProvider.notifier).sincronizar();
    if (!context.mounted) return;
    final cobrador = ref.read(sesionProvider).value?.nombre ?? '';
    final texto = textoRecibo(abono: abono, vista: v, saldo: v.credito.saldo - abono.monto, cobrador: cobrador);
    await showDialog<void>(
      context: context,
      builder: (c) {
        final tema = Theme.of(c);
        return AlertDialog(
          icon: Icon(Icons.check_circle, color: c.estado.exito, size: 32),
          title: Text('Abono de ${dinero(abono.monto)} guardado'),
          content: SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: tema.colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
              child: Text(texto, style: tema.textTheme.bodyMedium!.merge(cifras)),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cerrar')),
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: texto));
                Navigator.pop(c);
                aviso(context, 'Recibo copiado');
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
        );
      },
    );
  }

  Future<void> _registrarVisita(BuildContext context, WidgetRef ref, CreditoVista v) async {
    final ubicacionF = ubicacionActual();
    final datos = await showModalBottomSheet<_DatosVisita>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _FormVisita(),
    );
    if (datos == null || !context.mounted) return;
    try {
      await conEspera(context, 'Guardando visita…', () async {
        final repo = await ref.read(repositorioProvider.future);
        final ubicacion = await ubicacionF;
        await repo.registrarVisita(
          clienteId: v.cliente.id,
          creditoId: v.credito.id,
          resultado: datos.resultado,
          fechaPromesa: datos.fechaPromesa,
          observacion: datos.observacion,
          latitud: ubicacion.lat,
          longitud: ubicacion.lng,
        );
      });
    } catch (e) {
      if (context.mounted) aviso(context, mensajeError(e), error: true);
      return;
    }
    ref.read(sincronizacionProvider.notifier).sincronizar();
    if (context.mounted) aviso(context, 'Visita registrada');
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
        child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
      );
}

class _Fila extends StatelessWidget {
  const _Fila(this.titulo, this.valor, {this.negrita = false, this.color});
  final String titulo;
  final String valor;
  final bool negrita;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Text(titulo, style: tema.textTheme.bodyMedium!.copyWith(color: tema.colorScheme.onSurfaceVariant))),
        Text(valor, style: tema.textTheme.bodyLarge!.merge(cifras).copyWith(fontWeight: negrita ? FontWeight.w700 : null, color: color)),
      ]),
    );
  }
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
  late final _monto = TextEditingController(text: _texto(_sugerido()));

  /// Con coma decimal, como el resto de montos de la app ("10,00").
  static String _texto(int centavos) => aDecimal(centavos).replaceAll('.', ',');
  final _observacion = TextEditingController();
  String _forma = 'EFECTIVO';
  String? _error;

  @override
  void initState() {
    super.initState();
    // Todo seleccionado: si el cliente paga otro valor, basta con escribirlo encima.
    _monto.selection = TextSelection(baseOffset: 0, extentOffset: _monto.text.length);
  }

  int _sugerido() {
    final v = widget.vista;
    final porVisita = v.porVisita;
    return porVisita < v.credito.saldo ? porVisita : v.credito.saldo;
  }

  int? _montoActual() {
    try {
      return aCentavos(_monto.text);
    } catch (_) {
      return null;
    }
  }

  /// Montos que el cobrador cobra a diario, sin repetir valores.
  List<(String, int)> _rapidos() {
    final v = widget.vista;
    final s = v.situacionAl(hoyEcuador());
    final saldo = v.credito.saldo;
    final vistos = <int>{};
    return [
      ('Por visita', v.porVisita),
      ('Falta del mes', s.faltaMesActual),
      ('Al día', s.total),
      ('Todo el saldo', saldo),
    ].map((o) => (o.$1, o.$2 > saldo ? saldo : o.$2)).where((o) => o.$2 > 0 && vistos.add(o.$2)).toList();
  }

  void _guardar() {
    final monto = _montoActual();
    if (monto == null) return setState(() => _error = 'Escriba un monto válido, por ejemplo 10 o 10,50');
    if (monto <= 0) return setState(() => _error = 'El monto debe ser mayor a 0');
    if (monto > widget.vista.credito.saldo) return setState(() => _error = 'Supera el saldo (${dinero(widget.vista.credito.saldo)})');
    Navigator.pop(context, _DatosAbono(monto, _forma, _observacion.text.trim().isEmpty ? null : _observacion.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final actual = _montoActual();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Registrar abono', style: tema.textTheme.titleLarge),
        const SizedBox(height: 16),
        TextField(
          controller: _monto,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: tema.textTheme.headlineSmall!.merge(cifras),
          decoration: InputDecoration(labelText: 'Monto', prefixText: '\$ ', errorText: _error),
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _guardar(),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (nombre, valor) in _rapidos())
            ChoiceChip(
              label: Text('$nombre ${dinero(valor)}'),
              selected: actual == valor,
              onSelected: (_) => setState(() {
                _monto.text = _texto(valor);
                _error = null;
              }),
            ),
        ]),
        const SizedBox(height: 16),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'EFECTIVO', label: Text('Efectivo'), icon: Icon(Icons.payments_outlined)),
            ButtonSegment(value: 'TRANSFERENCIA', label: Text('Transferencia'), icon: Icon(Icons.account_balance_outlined)),
          ],
          selected: {_forma},
          onSelectionChanged: (s) => setState(() => _forma = s.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _observacion,
          decoration: const InputDecoration(labelText: 'Observación (opcional)'),
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _guardar,
          child: Text(actual != null && actual > 0 ? 'Guardar abono de ${dinero(actual)}' : 'Guardar abono'),
        ),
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

  Future<void> _elegirFecha() async {
    final hoy = hoyEcuador();
    final f = await showDatePicker(context: context, firstDate: hoy, lastDate: hoy.add(const Duration(days: 60)), initialDate: _promesa ?? hoy);
    if (f != null) setState(() => _promesa = DateTime.utc(f.year, f.month, f.day));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Visita sin pago', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('¿Qué pasó en la visita?', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _resultados.entries
              .map((e) => ChoiceChip(label: Text(e.value), selected: _resultado == e.key, onSelected: (_) => setState(() => _resultado = e.key)))
              .toList(),
        ),
        if (_resultado == 'PROMESA_PAGO') ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text(_promesa == null ? 'Elegir fecha de pago' : 'Pagará el ${formatoFecha.format(_promesa!)}'),
            onPressed: _elegirFecha,
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _observacion,
          decoration: const InputDecoration(labelText: 'Observación (opcional)'),
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _DatosVisita(_resultado, _promesa, _observacion.text.trim().isEmpty ? null : _observacion.text.trim()),
          ),
          child: const Text('Guardar visita'),
        ),
      ]),
    );
  }
}
