import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../estado/proveedores.dart';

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
  String? _error;
  bool _verServidor = false;

  @override
  void initState() {
    super.initState();
    ref.read(ultimoServidorProvider.future).then((s) => _servidor.text = s);
  }

  Future<void> _entrar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await ref.read(sesionProvider.notifier).entrar(_servidor.text.trim(), _usuario.text.trim(), _clave.text);
      // Primera bajada completa de la ruta.
      await ref.read(sincronizacionProvider.notifier).sincronizar();
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('G&D Cobro', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                const Text('Ingreso de cobradores', textAlign: TextAlign.center),
                const SizedBox(height: 32),
                TextField(controller: _usuario, decoration: const InputDecoration(labelText: 'Usuario'), autocorrect: false),
                const SizedBox(height: 12),
                TextField(
                  controller: _clave,
                  decoration: const InputDecoration(labelText: 'Clave'),
                  obscureText: true,
                  onSubmitted: (_) => _entrar(),
                ),
                if (_verServidor) ...[
                  const SizedBox(height: 12),
                  TextField(controller: _servidor, decoration: const InputDecoration(labelText: 'Servidor'), keyboardType: TextInputType.url),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _cargando ? null : _entrar,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _cargando ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Entrar'),
                  ),
                ),
                TextButton(onPressed: () => setState(() => _verServidor = !_verServidor), child: const Text('Configurar servidor')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
