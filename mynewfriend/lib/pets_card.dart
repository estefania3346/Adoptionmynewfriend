import 'package:flutter/material.dart';
 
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
  });
 
  @override
  Widget build(BuildContext context) {
    final esHembra = sexo == 'Hembra';
 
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
                    Image.asset(
                      rutaImagen,
                      fit: BoxFit.cover, // Mismo estilo para todas las imágenes
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.placeholderImagen,
                        alignment: Alignment.center,
                        child: const Icon(Icons.pets, size: 40, color: Color(0xFFB9B9B9)),
                      ),
                    ),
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
                            border: Border.all(color: const Color(0xFF9D9D9D), width: 0.8),
                          ),
                          child: Icon(
                            esFavorito ? Icons.favorite : Icons.favorite_border,
                            size: 17,
                            color: esFavorito ? AppColors.primario : const Color(0xFF262626),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                      color: esHembra ? AppColors.primario : AppColors.complemento,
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
