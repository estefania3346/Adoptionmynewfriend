import 'package:flutter/material.dart';

import 'acercade_screen.dart';
import 'auth_repository.dart';
import 'auth_screen.dart';
import 'core_theme.dart';
import 'modificardatos_screen.dart';

/// Pantalla "Mi perfil" (frame "perfil" del Figma).
class PerfilScreen extends StatefulWidget {
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const PerfilScreen({
    super.key,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final Map<String, String> _datos = {
    'nombre': 'Ana Pérez Hernández',
    'telefono': '771 123 4567',
    'ubicacion': 'Centro, Pachuca',
    'vivienda': 'Casa con patio',
    'mascotas': 'Sí, 1 perro',
    'hogarTemporal': 'Disponible',
  };

  void _editarDatos() {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ModificarDatosScreen(
          datosIniciales: Map<String, String>.of(_datos),
          onTabChanged: widget.onTabChanged,
          onFavoritos: widget.onFavoritos,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        elevation: 0,
        toolbarHeight: 90,
        titleSpacing: 20,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MI CUENTA',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Color(0xFF777777),
                letterSpacing: 0.9,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Mi perfil',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.normal,
                color: AppColors.textoprincipal,
                letterSpacing: -0.72,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              tooltip: 'Favoritos',
              onPressed: widget.onFavoritos,
              icon: const Icon(Icons.favorite_border, color: Color(0xFF262626)),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF9F9F9),
                side: const BorderSide(color: Color(0xFFB9B9B9), width: 0.8),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          // Tarjeta con foto, nombre y correo
          _Tarjeta(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.placeholderImagen,
                  child: Icon(
                    Icons.person_outline,
                    size: 28,
                    color: Color(0xFF555555),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mi cuenta',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textoprincipal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Correo del usuario que inició sesión
                      Text(
                        AuthRepository().usuarioActual?.email ?? '',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color.fromARGB(255, 129, 101, 177),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Adoptante · Pachuca, Hgo.',
                        style: TextStyle(fontSize: 8, color: Color(0xFF777777)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Datos personales (por ahora de ejemplo)
          _Tarjeta(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Datos personales',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textoprincipal,
                      ),
                    ),
                    _BotonCircular(icono: Icons.edit, onTap: _editarDatos),
                  ],
                ),
                const SizedBox(height: 8),
                _Dato(titulo: 'Nombre completo', valor: _datos['nombre']!),
                _Dato(titulo: 'Teléfono', valor: _datos['telefono']!),
                _Dato(
                  titulo: 'Colonia o municipio',
                  valor: _datos['ubicacion']!,
                ),
                _Dato(titulo: 'Tipo de vivienda', valor: _datos['vivienda']!),
                _Dato(
                  titulo: '¿Tienes otras mascotas?',
                  valor: _datos['mascotas']!,
                ),
                const Divider(height: 1, color: Color(0xFFD1D1D1)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Hogar temporal',
                        style: TextStyle(fontSize: 9, color: Color(0xFF606060)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCCB6EAE8),
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                        child: Text(
                          _datos['hogarTemporal']!,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF505050),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Botón Modificar mis datos
          SizedBox(
            height: 42,
            child: ElevatedButton.icon(
              onPressed: () {
                _editarDatos();
              },
              icon: const Icon(Icons.edit, size: 15),
              label: const Text(
                'Modificar mis datos',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secundario,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Accesos
          _Tarjeta(
            child: Column(
              children: [
                _Acceso(
                  icono: Icons.favorite_border,
                  texto: 'Mis favoritos',
                  onTap: widget.onFavoritos,
                ),
                _Acceso(
                  icono: Icons.info_outline,
                  texto: 'Acerca de',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AcercaDeScreen(
                          onTabChanged: widget.onTabChanged,
                          onFavoritos: widget.onFavoritos,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: Color(0xFFD1D1D1)),
                _Acceso(
                  icono: Icons.logout,
                  texto: 'Cerrar sesión',
                  color: AppColors.error,
                  mostrarFlecha: false,
                  onTap: () {
                    // TODO: llamar aquí al método de AuthRepository que cierra sesión
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AuthScreen(),
                      ),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        onTap: widget.onTabChanged,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFF8F8F8),
        selectedItemColor: AppColors.primario,
        unselectedItemColor: AppColors.deshabilitado,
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

/// Recuadro blanco con borde gris.
class _Tarjeta extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const _Tarjeta({required this.child, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borde, width: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
      ),
      child: child,
    );
  }
}

/// Renglón de "Datos personales": título a la izquierda, valor a la derecha.
class _Dato extends StatelessWidget {
  final String titulo;
  final String valor;

  const _Dato({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 1, color: Color(0xFFD1D1D1)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                titulo,
                style: const TextStyle(fontSize: 9, color: Color(0xFF606060)),
              ),
              Text(
                valor,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textoprincipal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Renglón de acceso (Mis favoritos, Acerca de, Cerrar sesión).
class _Acceso extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback onTap;
  final Color color;
  final bool mostrarFlecha;

  const _Acceso({
    required this.icono,
    required this.texto,
    required this.onTap,
    this.color = AppColors.textoprincipal,
    this.mostrarFlecha = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorIcono = color == AppColors.textoprincipal
        ? AppColors.secundario
        : color;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 38,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icono, size: 15, color: colorIcono),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  texto,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
              if (mostrarFlecha)
                const Icon(
                  Icons.chevron_right,
                  size: 14,
                  color: Color(0xFF777777),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón redondo pequeño (editar).
class _BotonCircular extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;

  const _BotonCircular({required this.icono, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF9D9D9D), width: 0.8),
        ),
        child: Icon(icono, size: 13, color: const Color(0xFF262626)),
      ),
    );
  }
}
