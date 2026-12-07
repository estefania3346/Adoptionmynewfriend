import 'package:flutter/material.dart';

import 'core_theme.dart';

/// Muestra la foto de una mascota.
///
/// - Si [ruta] empieza con `http` (por ejemplo un link de Drive), la carga desde internet.
/// - Si no, la carga como asset (por ejemplo `Imagenes/1.png`).
/// - Si la ruta está vacía o la imagen falla, muestra un ícono de respaldo.
class PetImage extends StatelessWidget {
  final String ruta;
  final BoxFit fit;
  final double tamanoIcono;

  const PetImage({
    super.key,
    required this.ruta,
    this.fit = BoxFit.cover,
    this.tamanoIcono = 40,
  });

  @override
  Widget build(BuildContext context) {
    final respaldo = _PetImagePlaceholder(tamanoIcono: tamanoIcono);

    if (ruta.isEmpty) return respaldo;

    if (ruta.startsWith('http')) {
      return Image.network(
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        ruta,
        fit: fit,
        width: double.infinity,
        loadingBuilder: (context, child, progreso) {
          if (progreso == null) return child;
          return Container(
            color: AppColors.placeholderImagen,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(color: AppColors.primario),
          );
        },
        errorBuilder: (context, error, stackTrace) => respaldo,
      );
    }

    return Image.asset(
      ruta,
      fit: fit,
      width: double.infinity,
      errorBuilder: (context, error, stackTrace) => respaldo,
    );
  }
}

class _PetImagePlaceholder extends StatelessWidget {
  final double tamanoIcono;

  const _PetImagePlaceholder({required this.tamanoIcono});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.placeholderImagen,
      alignment: Alignment.center,
      child: Icon(
        Icons.pets,
        size: tamanoIcono,
        color: const Color(0xFFB9B9B9),
      ),
    );
  }
}
