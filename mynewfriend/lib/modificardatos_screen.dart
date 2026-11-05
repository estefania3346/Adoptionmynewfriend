import 'package:flutter/material.dart';

import 'core_theme.dart';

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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabActual,
        onTap: onTabChanged,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFF8F8F8),
        selectedItemColor: AppColors.primario,
        unselectedItemColor: AppColors.deshabilitado,
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Solicitudes'),
          BottomNavigationBarItem(
            icon: Icon(Icons.report_rounded),
            label: 'Reportar',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class ModificarDatosScreen extends StatefulWidget {
  final Map<String, String> datosIniciales;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const ModificarDatosScreen({
    super.key,
    required this.datosIniciales,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  State<ModificarDatosScreen> createState() => _ModificarDatosScreenState();
}

class _ModificarDatosScreenState extends State<ModificarDatosScreen> {
  late final TextEditingController _nombreController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _ubicacionController;
  late final TextEditingController _viviendaController;
  late final TextEditingController _mascotasController;
  late final TextEditingController _hogarTemporalController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(
      text: widget.datosIniciales['nombre'] ?? '',
    );
    _telefonoController = TextEditingController(
      text: widget.datosIniciales['telefono'] ?? '',
    );
    _ubicacionController = TextEditingController(
      text: widget.datosIniciales['ubicacion'] ?? '',
    );
    _viviendaController = TextEditingController(
      text: widget.datosIniciales['vivienda'] ?? '',
    );
    _mascotasController = TextEditingController(
      text: widget.datosIniciales['mascotas'] ?? '',
    );
    _hogarTemporalController = TextEditingController(
      text: widget.datosIniciales['hogarTemporal'] ?? '',
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _ubicacionController.dispose();
    _viviendaController.dispose();
    _mascotasController.dispose();
    _hogarTemporalController.dispose();
    super.dispose();
  }

  void _cerrarSinGuardar() {
    Navigator.pop<void>(context);
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      tabActual: 3,
      onTabChanged: widget.onTabChanged,
      onFavoritos: widget.onFavoritos,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _campo('Nombre completo', _nombreController),
          _campo('Teléfono', _telefonoController),
          _campo('Colonia o municipio', _ubicacionController),
          _campo('Tipo de vivienda', _viviendaController),
          _campo('¿Tienes otras mascotas?', _mascotasController),
          _campo('Disponibilidad de hogar temporal', _hogarTemporalController),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: _cerrarSinGuardar,
              child: const Text('Volver al perfil sin guardar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _campo(String etiqueta, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
