import 'package:flutter/material.dart';

import 'pet_image.dart';
import 'core_theme.dart';

/// Tarjeta de mascota para la cuadrícula del catálogo.
class PetCard extends StatelessWidget {
  final String nombre;
  final String especie;
  final String edad;
  final String tamano;
  final String sexo;
  final String rutaImagen;
  final bool esFavorito;
  final VoidCallback onFavorito;
  final VoidCallback onTap;

  /// Si trae texto, la tarjeta se muestra como "caso de éxito":
  /// solo la foto, el nombre y este texto (sin favorito ni datos).
  final String? textoAdopcion;

  const PetCard({
    super.key,
    required this.nombre,
    required this.especie,
    required this.edad,
    required this.tamano,
    required this.sexo,
    required this.rutaImagen,
    required this.esFavorito,
    required this.onFavorito,
    required this.onTap,
    this.textoAdopcion,
  });

  @override
  Widget build(BuildContext context) {
    final esHembra = sexo == 'Hembra';
    final esCasoExito = textoAdopcion != null;

    // Material transparente para que la animación Hero no marque error.
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.borde, width: 0.8),
            borderRadius: BorderRadius.circular(AppRadius.tarjeta),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto + botón de favorito
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PetImage(ruta: rutaImagen),
                    if (esCasoExito)
                      Positioned(
                        top: 7,
                        left: 7,
                        child: _EtiquetaAdoptado(esHembra: esHembra),
                      )
                    else
                      Positioned(
                        top: 7,
                        right: 7,
                        child: GestureDetector(
                          onTap: onFavorito,
                          child: Container(
                            width: 27,
                            height: 27,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F6F6),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF9D9D9D),
                                width: 0.8,
                              ),
                            ),
                            child: Icon(
                              esFavorito
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 17,
                              color: esFavorito
                                  ? AppColors.primario
                                  : const Color(0xFF262626),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (esCasoExito)
                // Nombre y texto de la adopción
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textoprincipal,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        textoAdopcion!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 8.5,
                          height: 1.3,
                          color: AppColors.textosecundario,
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Nombre, datos y sexo
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 8, 6, 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textoprincipal,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$especie · $edad · $tamano',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 8.5,
                                color: AppColors.textosecundario,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        esHembra ? Icons.female : Icons.male,
                        size: 20,
                        color: esHembra
                            ? AppColors.primario
                            : AppColors.complemento,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta "Adoptada/Adoptado" sobre la foto de un caso de éxito.
class _EtiquetaAdoptado extends StatelessWidget {
  final bool esHembra;

  const _EtiquetaAdoptado({required this.esHembra});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primario,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite, size: 10, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            esHembra ? 'Adoptada' : 'Adoptado',
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
