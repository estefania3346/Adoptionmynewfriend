import 'package:flutter/material.dart';

import 'core_theme.dart';

/// Índices de las pestañas de la barra inferior.
/// Úsalos en lugar de números sueltos (Pestana.donar en vez de 3).
class Pestana {
  static const int inicio = 0;
  static const int solicitudes = 1;
  static const int reportar = 2;
  static const int donar = 3;
  static const int perfil = 4;
}

/// Barra de navegación inferior que comparten todas las pantallas.
/// Si se agrega o quita una pestaña, solo se cambia aquí.
class BarraNavegacion extends StatelessWidget {
  /// Pestaña marcada. Usa -1 si ninguna (por ejemplo en Favoritos).
  final int actual;
  final ValueChanged<int>? onTap;

  const BarraNavegacion({super.key, required this.actual, this.onTap});

  @override
  Widget build(BuildContext context) {
    final ninguna = actual < 0;
    return BottomNavigationBar(
      currentIndex: ninguna ? 0 : actual,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFFF8F8F8),
      selectedItemColor: ninguna ? AppColors.deshabilitado : AppColors.primario,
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
        BottomNavigationBarItem(
          icon: Icon(Icons.volunteer_activism),
          label: 'Donar',
        ),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],
    );
  }
}
