import 'package:flutter/material.dart';

/// Pantalla "Mis favoritos" - mynewFriend
/// Diseño estático (Etapa 1). Los datos son de ejemplo.
class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key});

  // Paleta del diseño
  static const Color headerColor = Color(0xFFD8D5EC); // lavanda
  static const Color fondo = Color(0xFFF7F7F7);
  static const Color rosa = Color(0xFFE8336D);
  static const Color turquesa = Color(0xFFB8E8E6);
  static const Color gris = Color(0xFFBDBDBD);
  static const Color textoSecundario = Color(0xFF757575);

  @override
  Widget build(BuildContext context) {
    final favoritos = [
      {'nombre': 'Michi', 'detalle': 'Gato · 1 año · Pequeño'},
      {'nombre': 'Canela', 'detalle': 'Perro · 2 años · Mediano'},
    ];

    return Scaffold(
      backgroundColor: fondo,
      body: Column(
        children: [
          _encabezado(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              children: [
                for (final f in favoritos)
                  _TarjetaFavorito(
                    nombre: f['nombre']!,
                    detalle: f['detalle']!,
                  ),
                const SizedBox(height: 12),
                _estadoVacio(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _barraInferior(),
    );
  }

  // ---------- Encabezado lavanda ----------
  Widget _encabezado(BuildContext context) {
    return Container(
      color: headerColor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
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
                    child: const Icon(Icons.chevron_left,
                        size: 22, color: Colors.black),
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
  Widget _estadoVacio() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: turquesa,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: rosa,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite_border,
                color: Colors.white, size: 24),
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
            style: TextStyle(fontSize: 10, color: textoSecundario),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              // TODO: navegar al catálogo
            },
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
    Widget item(IconData icono, String texto) {
      return Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: gris, size: 24),
            const SizedBox(height: 4),
            Text(
              texto,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: gris,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: fondo,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              item(Icons.home, 'Inicio'),
              item(Icons.pets, 'Solicitudes'),
              item(Icons.error, 'Reportar'),
              item(Icons.person, 'Perfil'),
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

  const _TarjetaFavorito({required this.nombre, required this.detalle});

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
          // Imagen placeholder con corazón
          SizedBox(
            width: 80,
            height: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _PlaceholderPainter()),
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: const Icon(Icons.favorite,
                        size: 14, color: FavoritosScreen.rosa),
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
                  const Text(
                    'Conoce su historia',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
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

// ---------- Recuadro gris con X (placeholder de foto) ----------
class _PlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fondo = Paint()..color = const Color(0xFFD9D9D9);
    canvas.drawRect(Offset.zero & size, fondo);

    final linea = Paint()
      ..color = const Color(0xFFA6A6A6)
      ..strokeWidth = 1;
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), linea);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), linea);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
