import 'package:flutter/material.dart';

import 'solicitudes_screen.dart';

class PerfilScreen extends StatelessWidget {
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const PerfilScreen({
    super.key,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  Widget build(BuildContext context) {
    return DestinationShell(
      titulo: 'perfil',
      tabActual: 3,
      onTabChanged: onTabChanged,
      onFavoritos: onFavoritos,
      body: const Center(child: Text('Pantalla de perfil')),
    );
  }
}
