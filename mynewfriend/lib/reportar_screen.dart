import 'package:flutter/material.dart';

import 'solicitudes_screen.dart';

class ReportarScreen extends StatelessWidget {
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const ReportarScreen({
    super.key,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  Widget build(BuildContext context) {
    return DestinationShell(
      titulo: 'reportar',
      tabActual: 2,
      onTabChanged: onTabChanged,
      onFavoritos: onFavoritos,
      body: const Center(child: Text('Pantalla para reportar')),
    );
  }
}
