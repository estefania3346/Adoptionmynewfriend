import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'donar_screen.dart' show DonarScreen;

/// Estructura base de las pantallas: header + contenido + barra inferior.
/// (Código que ya estaba en este archivo; se conserva por si otra pantalla lo usa.)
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
              'acerca de',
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

/// Pantalla "Acerca de" (frame "datos empresa" del Figma).
class AcercaDeScreen extends StatelessWidget {
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const AcercaDeScreen({
    super.key,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        elevation: 0,
        toolbarHeight: 90,
        foregroundColor: AppColors.textoprincipal,
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CONÓCENOS',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: Color(0xFF777777),
                letterSpacing: 0.9,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Sobre mynewFriend',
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
              onPressed: onFavoritos,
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
        padding: const EdgeInsets.fromLTRB(18, 15, 18, 24),
        children: [
          // Tarjeta rosa con logo y nombre
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0x30E42C64), // Rosa al 19 %
              border: Border.all(color: const Color(0xFFB7B7B7), width: 0.8),
              borderRadius: BorderRadius.circular(AppRadius.tarjeta),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Image.asset(
                    'Imagenes/logo.png',
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 56,
                      height: 56,
                      color: AppColors.placeholderImagen,
                      child: const Icon(Icons.pets, color: Color(0xFFA8A8A8)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'mynewFriend',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primario,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Rescate y adopción en Pachuca',
                      style: TextStyle(fontSize: 9, color: Color(0xFF6A6A6A)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const _Seccion(
            titulo: 'Nuestra misión',
            child: _Parrafo(
              'Conectar animales rescatados con hogares responsables y acompañar cada adopción.',
            ),
          ),
          const _Seccion(
            titulo: '¿Por qué ItiKaax?',
            child: _Parrafo(
              'Nuestro nombre representa el cuidado de la tierra y de quienes la habitan.',
            ),
          ),
          const _Seccion(
            titulo: 'Requisitos para adoptar',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Renglon(
                  icono: Icons.check_circle_outline,
                  texto: 'Mayor de 18 años',
                ),
                _Renglon(
                  icono: Icons.check_circle_outline,
                  texto: 'Identificación y comprobante de domicilio',
                ),
                _Renglon(
                  icono: Icons.check_circle_outline,
                  texto: 'Compromiso de esterilización',
                ),
              ],
            ),
          ),
          const _Seccion(
            titulo: 'Contacto',
            conLinea: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Renglon(icono: Icons.mail_outline, texto: 'hola@itikaax.mx'),
                _Renglon(icono: Icons.phone_outlined, texto: '771 123 4567'),
                _Renglon(
                  icono: Icons.alternate_email,
                  texto: '@itikaax.pachuca',
                ),
              ],
            ),
          ),

          // Donaciones
          const SizedBox(height: 16),
          const Text(
            'Apoya a los animales',
            style: TextStyle(fontSize: 13, color: AppColors.textoprincipal),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tu donativo ayuda a cuidar a los animales rescatados.',
            style: TextStyle(fontSize: 9, color: Color(0xFF606060)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => DonarScreen(
                      onTabChanged: onTabChanged,
                      onFavoritos: onFavoritos,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.favorite_border, size: 15),
              label: const Text(
                'Donar a ItiKaax',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primario,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        onTap: onTabChanged,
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

/// Bloque con título y contenido, separado por una línea abajo.
class _Seccion extends StatelessWidget {
  final String titulo;
  final Widget child;
  final bool conLinea;

  const _Seccion({
    required this.titulo,
    required this.child,
    this.conLinea = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 13),
      decoration: BoxDecoration(
        border: conLinea
            ? const Border(
                bottom: BorderSide(color: Color(0xFFD1D1D1), width: 0.8),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textoprincipal,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _Parrafo extends StatelessWidget {
  final String texto;

  const _Parrafo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        fontSize: 10,
        height: 1.5,
        color: Color(0xFF606060),
      ),
    );
  }
}

/// Renglón con ícono y texto (requisitos y contacto).
class _Renglon extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Renglon({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(icono, size: 15, color: const Color(0xFF555555)),
          const SizedBox(width: 7),
          Text(
            texto,
            style: const TextStyle(fontSize: 9.5, color: Color(0xFF595959)),
          ),
        ],
      ),
    );
  }
}
