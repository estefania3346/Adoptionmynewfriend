import 'package:flutter/material.dart';

import 'core_theme.dart';

class DestinationShell extends StatelessWidget {
  final String titulo;
  final Widget body;
  final int tabActual;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const DestinationShell({
    super.key,
    required this.titulo,
    required this.body,
    required this.tabActual,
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
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Row(
          children: [
            const Icon(Icons.pets, color: AppColors.secundario, size: 22),
            const SizedBox(width: 8),
            Text(
              titulo,
              style: const TextStyle(
                color: AppColors.primario,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.4,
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
              icon: const Icon(
                Icons.favorite_border,
                size: 20,
                color: Color(0xFF262626),
              ),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF6F6F6),
                side: const BorderSide(color: Color(0xFF9D9D9D), width: 0.8),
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

class SolicitudesScreen extends StatelessWidget {
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const SolicitudesScreen({
    super.key,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  Widget build(BuildContext context) {
    return DestinationShell(
      titulo: 'mis solicitudes',
      tabActual: 1,
      onTabChanged: onTabChanged,
      onFavoritos: onFavoritos,
      body: const Center(child: Text('Pantalla de solicitudes')),
    );
  }
}
