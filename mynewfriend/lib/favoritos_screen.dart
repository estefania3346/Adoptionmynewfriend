import 'package:flutter/material.dart';

import 'pet_image.dart';
import 'pets_model.dart';
import 'pets_details_screen.dart';
import 'barra_navegacion.dart';

/// Pantalla "Mis favoritos" - mynewFriend
/// Recibe las mascotas de Firestore y el Set de favoritos del catálogo.
class FavoritosScreen extends StatefulWidget {
  /// Mascotas cargadas desde Firestore (viene de HomeScreen).
  final List<Pet> mascotas;

  /// Ids de las mascotas favoritas (viene de HomeScreen, guardados en Firestore).
  final Set<String> favoritos;

  /// Función del catálogo para agregar/quitar un favorito.
  final void Function(String petId) onFavorito;
  final ValueChanged<int> onTabChanged;

  const FavoritosScreen({
    super.key,
    required this.mascotas,
    required this.favoritos,
    required this.onFavorito,
    required this.onTabChanged,
  });

  // Paleta del diseño
  static const Color headerColor = Color(0xFFD8D5EC); // lavanda
  static const Color fondo = Color(0xFFF7F7F7);
  static const Color rosa = Color(0xFFE8336D);
  static const Color turquesa = Color(0xFFB8E8E6);
  static const Color gris = Color(0xFFBDBDBD);
  static const Color textoSecundario = Color(0xFF757575);

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  void _quitarFavorito(String petId) {
    widget.onFavorito(petId); // actualiza el catálogo y Firestore
    setState(() {}); // actualiza esta pantalla
  }

  @override
  Widget build(BuildContext context) {
    // Solo las mascotas cuyo id está en el Set de favoritos.
    final listaFavoritos = widget.mascotas
        .where((m) => widget.favoritos.contains(m.id))
        .toList();

    return Scaffold(
      backgroundColor: FavoritosScreen.fondo,
      body: Column(
        children: [
          _encabezado(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final mascota in listaFavoritos)
                  _TarjetaFavorito(
                    nombre: mascota.nombre,
                    detalle:
                        '${mascota.especie} · ${mascota.edad} · ${mascota.tamano}',
                    rutaImagen: mascota.rutaImagen,
                    onQuitar: () => _quitarFavorito(mascota.id),
                    onHistoria: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PetsDetailsScreen(
                            mascota: mascota,
                            esFavorito: widget.favoritos.contains(mascota.id),
                            onFavorito: () => widget.onFavorito(mascota.id),
                          ),
                        ),
                      );
                      setState(() {}); // por si lo quitó desde el detalle
                    },
                  ),
                if (listaFavoritos.isEmpty) _estadoVacio(context),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BarraNavegacion(
        actual: -1, // en Favoritos ninguna va marcada; en las demás usa Pestana.solicitudes, Pestana.donar, etc.
        onTap: widget.onTabChanged,
      ),
    );
  }

  // ---------- Encabezado lavanda ----------
  Widget _encabezado(BuildContext context) {
    return Container(
      color: FavoritosScreen.headerColor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          width: double.infinity,
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Text(
                'Mis favoritos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              Positioned(
                left: 16,
                child: GestureDetector(
                  onTap: () => Navigator.maybePop(context),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Icon(
                      Icons.chevron_left,
                      size: 22,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Tarjeta "Aún no tienes favoritos" ----------
  Widget _estadoVacio(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: FavoritosScreen.turquesa,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: FavoritosScreen.rosa,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Aún no tienes favoritos',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Explora el catálogo y guarda a quienes quieras conocer.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: FavoritosScreen.textoSecundario,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => Navigator.maybePop(context), // regresa al catálogo
            child: const Text(
              'Explora el catálogo →',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A0DAB),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Barra inferior ----------
  Widget _barraInferior() {
    Widget item(IconData icono, String texto, int index) {
      return Expanded(
        child: InkWell(
          onTap: () => widget.onTabChanged(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, color: FavoritosScreen.gris, size: 24),
              const SizedBox(height: 4),
              Text(
                texto,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: FavoritosScreen.gris,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: FavoritosScreen.fondo,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              item(Icons.home_rounded, 'Inicio', 0),
              item(Icons.pets, 'Solicitudes', 1),
              item(Icons.report_rounded, 'Reportar', 2),
              item(Icons.person, 'Perfil', 3),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Tarjeta de un favorito ----------
class _TarjetaFavorito extends StatelessWidget {
  final String nombre;
  final String detalle;
  final String rutaImagen;
  final VoidCallback onQuitar;
  final VoidCallback onHistoria;

  const _TarjetaFavorito({
    required this.nombre,
    required this.detalle,
    required this.rutaImagen,
    required this.onQuitar,
    required this.onHistoria,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          // Foto con corazón (tocar el corazón lo quita de favoritos)
          SizedBox(
            width: 80,
            height: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: PetImage(ruta: rutaImagen, tamanoIcono: 24),
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: GestureDetector(
                    onTap: onQuitar,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(
                        Icons.favorite,
                        size: 14,
                        color: FavoritosScreen.rosa,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Textos
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    nombre,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detalle,
                    style: const TextStyle(
                      fontSize: 9,
                      color: FavoritosScreen.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: onHistoria,
                    child: const Text(
                      'Conoce su historia',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
