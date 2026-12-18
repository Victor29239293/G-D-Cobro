import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/api.dart';
import '../estado/proveedores.dart';
import 'comun.dart';

class LoginPantalla extends ConsumerStatefulWidget {
  const LoginPantalla({super.key});

  @override
  ConsumerState<LoginPantalla> createState() => _LoginPantallaState();
}

class _LoginPantallaState extends ConsumerState<LoginPantalla> {
  final _servidor = TextEditingController();
  final _usuario = TextEditingController();
  final _clave = TextEditingController();
  bool _cargando = false;
  bool _verClave = false;
  String? _error;
  bool _verServidor = false;

  @override
  void initState() {
    super.initState();
    ref.read(ultimoServidorProvider.future).then((s) {
      if (mounted) setState(() => _servidor.text = s);
    });
  }

  Future<void> _entrar() async {
    if (_usuario.text.trim().isEmpty || _clave.text.isEmpty) {
      setState(() => _error = 'Escriba su usuario y su clave.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await ref.read(sesionProvider.notifier).entrar(_servidor.text.trim(), _usuario.text.trim(), _clave.text);
      // Primera bajada completa de la ruta.
      await ref.read(sincronizacionProvider.notifier).sincronizar();
    } catch (e) {
      // Sin respuesta del servidor: casi siempre es la dirección o la señal, así que se muestra el campo.
      final sinConexion = e is ErrorConexion && !e.sesionVencida && e.mensaje == 'Sin conexión con el servidor';
      if (mounted) {
        setState(() {
          _error = sinConexion
              ? servidorFijo
                  ? 'No se pudo conectar con el servidor. Revise que tenga internet.'
                  : 'No se pudo conectar con el servidor. Revise que tenga internet y que la dirección sea correcta.'
              : mensajeError(e);
          if (sinConexion && !servidorFijo) _verServidor = true;
        });
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('G&D Cobro', style: tema.textTheme.headlineMedium!.copyWith(color: colores.primary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Cobradores y supervisor', style: tema.textTheme.bodyLarge!.copyWith(color: colores.onSurfaceVariant)),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _usuario,
                      enabled: !_cargando,
                      decoration: const InputDecoration(labelText: 'Usuario', prefixIcon: Icon(Icons.person_outline)),
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _clave,
                      enabled: !_cargando,
                      decoration: InputDecoration(
                        labelText: 'Clave',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _verClave ? 'Ocultar clave' : 'Mostrar clave',
                          icon: Icon(_verClave ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _verClave = !_verClave),
                        ),
                      ),
                      obscureText: !_verClave,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _entrar(),
                    ),
                    if (_verServidor) ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: _servidor,
                        enabled: !_cargando,
                        decoration: const InputDecoration(
                          labelText: 'Dirección del servidor',
                          helperText: 'Ejemplo: http://192.168.0.10:3000',
                          prefixIcon: Icon(Icons.dns_outlined),
                        ),
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: colores.errorContainer, borderRadius: BorderRadius.circular(12)),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Icon(Icons.error_outline, color: colores.onErrorContainer),
                          const SizedBox(width: 12),
                          Expanded(child: Text(_error!, style: TextStyle(color: colores.onErrorContainer))),
                        ]),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _cargando ? null : _entrar,
                      child: _cargando
                          ? const Row(mainAxisSize: MainAxisSize.min, children: [
                              SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                              SizedBox(width: 12),
                              Text('Entrando y descargando la ruta…'),
                            ])
                          : const Text('Entrar'),
                    ),
                    if (!servidorFijo) ...[
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: _cargando ? null : () => setState(() => _verServidor = !_verServidor),
                        icon: Icon(_verServidor ? Icons.expand_less : Icons.dns_outlined, size: 18),
                        label: Text(
                          _verServidor ? 'Ocultar servidor' : 'Servidor: ${_servidor.text.isEmpty ? '…' : _servidor.text}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
