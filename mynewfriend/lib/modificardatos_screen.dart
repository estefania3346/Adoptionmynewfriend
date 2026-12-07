import 'package:flutter/material.dart';

import 'barra_navegacion.dart';
import 'core_theme.dart';
import 'perfil_repository.dart';

/// Estructura base de las pantallas: header + contenido + barra inferior.
class BaseScreen extends StatelessWidget {
  final Widget body;
  final int tabActual;
  final ValueChanged<int>? onTabChanged;
  final VoidCallback? onFavoritos;
  final bool mostrarFavoritos;

  const BaseScreen({
    super.key,
    required this.body,
    this.tabActual = 0,
    this.onTabChanged,
    this.onFavoritos,
    this.mostrarFavoritos = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.pets, color: AppColors.secundario, size: 22),
            SizedBox(width: 8),
            Text(
              'modificar datos',
              style: TextStyle(
                color: AppColors.primario,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
        actions: [
          if (mostrarFavoritos)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: onFavoritos,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F6F6),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF9D9D9D),
                      width: 0.8,
                    ),
                  ),
                  child: const Icon(
                    Icons.favorite_border,
                    size: 20,
                    color: Color(0xFF262626),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: body,
      bottomNavigationBar: BarraNavegacion(
        actual: tabActual,
        onTap: onTabChanged,
      ),
    );
  }
}

/// Formulario "Modificar mis datos". Guarda en Firestore (`usuarios/{uid}`).
class ModificarDatosScreen extends StatefulWidget {
  final PerfilUsuario perfilInicial;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const ModificarDatosScreen({
    super.key,
    required this.perfilInicial,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  State<ModificarDatosScreen> createState() => _ModificarDatosScreenState();
}

class _ModificarDatosScreenState extends State<ModificarDatosScreen> {
  static const List<String> tiposVivienda = [
    'Casa con patio',
    'Casa sin patio',
    'Departamento',
    'Otro',
  ];

  final _formKey = GlobalKey<FormState>();
  final PerfilRepository _repositorio = PerfilRepository();

  late final TextEditingController _nombreController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _ubicacionController;
  late final TextEditingController _mascotasController;
  String? _tipoVivienda;
  late bool _tieneMascotas;
  late bool _hogarTemporal;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    final p = widget.perfilInicial;
    _nombreController = TextEditingController(text: p.nombre);
    _telefonoController = TextEditingController(text: p.telefono);
    _ubicacionController = TextEditingController(text: p.coloniaMunicipio);
    _mascotasController = TextEditingController(text: p.mascotasActuales);
    _tipoVivienda = tiposVivienda.contains(p.tipoVivienda)
        ? p.tipoVivienda
        : null;
    _tieneMascotas = p.tieneMascotas ?? false;
    _hogarTemporal = p.hogarTemporal ?? false;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _ubicacionController.dispose();
    _mascotasController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => guardando = true);

    final perfil = PerfilUsuario(
      nombre: _nombreController.text.trim(),
      // Solo dígitos: "771 123 4567" se guarda como "7711234567" (texto).
      telefono: _telefonoController.text.replaceAll(RegExp(r'\D'), ''),
      coloniaMunicipio: _ubicacionController.text.trim(),
      tipoVivienda: _tipoVivienda ?? '',
      tieneMascotas: _tieneMascotas,
      mascotasActuales: _mascotasController.text.trim(),
      hogarTemporal: _hogarTemporal,
    );

    try {
      await _repositorio.guardar(perfil);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tus datos se guardaron')));
      Navigator.pop<void>(context);
    } catch (e) {
      debugPrint('Error al guardar perfil: $e');
      if (!mounted) return;
      setState(() => guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudieron guardar tus datos. Revisa tu conexión.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      tabActual: 3,
      onTabChanged: widget.onTabChanged,
      onFavoritos: widget.onFavoritos,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            _campo(
              'Nombre completo',
              _nombreController,
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Escribe tu nombre completo'
                  : null,
            ),
            _campo(
              'Teléfono (10 dígitos)',
              _telefonoController,
              teclado: TextInputType.phone,
              validator: (v) {
                final digitos = (v ?? '').replaceAll(RegExp(r'\D'), '');
                return digitos.length == 10
                    ? null
                    : 'El teléfono debe tener 10 dígitos';
              },
            ),
            _campo(
              'Colonia o municipio',
              _ubicacionController,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe tu colonia o municipio'
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DropdownButtonFormField<String>(
                initialValue: _tipoVivienda,
                decoration: const InputDecoration(
                  labelText: 'Tipo de vivienda',
                  border: OutlineInputBorder(),
                ),
                items: tiposVivienda
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _tipoVivienda = v),
                validator: (v) =>
                    v == null ? 'Elige un tipo de vivienda' : null,
              ),
            ),
            _interruptor(
              '¿Tienes otras mascotas?',
              _tieneMascotas,
              (v) => setState(() => _tieneMascotas = v),
            ),
            // Solo aparece si tiene mascotas.
            if (_tieneMascotas)
              _campo(
                '¿Cuántas y de qué tipo? (ej. 2 perros, 1 gato)',
                _mascotasController,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Cuéntanos cuántas y de qué tipo'
                    : null,
              ),
            _interruptor(
              'Disponible para hogar temporal',
              _hogarTemporal,
              (v) => setState(() => _hogarTemporal = v),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 46,
              child: ElevatedButton(
                onPressed: guardando ? null : _guardar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secundario,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Guardar cambios',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: guardando ? null : () => Navigator.pop<void>(context),
              child: const Text('Volver sin guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(
    String etiqueta,
    TextEditingController controller, {
    TextInputType? teclado,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: teclado,
        validator: validator,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _interruptor(String texto, bool valor, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borde),
          borderRadius: BorderRadius.circular(4),
        ),
        child: SwitchListTile(
          title: Text(texto, style: const TextStyle(fontSize: 15)),
          value: valor,
          activeThumbColor: AppColors.secundario,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
