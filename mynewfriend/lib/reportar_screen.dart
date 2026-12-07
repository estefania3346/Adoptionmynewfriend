import 'package:flutter/material.dart';

import 'admin_repository.dart';
import 'barra_navegacion.dart';
import 'core_theme.dart';
import 'reportes_lista.dart';
import 'reportes_repository.dart';
import 'solicitudes_screen.dart';

/// Pantalla "Reportar" (frame "reportar" del Figma).
/// Guarda cada reporte en Firestore (colección `reportes`).
/// El usuario ve abajo "Mis reportes"; el admin ve aquí todos los reportes.
class ReportarScreen extends StatefulWidget {
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;

  const ReportarScreen({
    super.key,
    required this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  State<ReportarScreen> createState() => _ReportarScreenState();
}

class _ReportarScreenState extends State<ReportarScreen> {
  // Colores propios del diseño de esta pantalla
  static const Color moradoBorde = Color(0xFF3F35B5);
  static const Color moradoFondo = Color(0xFFE9E7F5);
  static const Color bordeCampo = Color(0xFF6E6E6E);
  static const Color textoGris = Color(0xFF707070);

  final _formKey = GlobalKey<FormState>();
  final _ubicacionCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();

  String tipoReporte = 'Animal abandonado'; // o 'Maltrato animal'
  String? tipoAnimal; // 'Perro' o 'Gato'
  bool anonimo = false;

  final ReportesRepository _repo = ReportesRepository();
  bool enviando = false;
  bool? _esAdmin; // null mientras se revisa

  @override
  void initState() {
    super.initState();
    AdminRepository()
        .esAdmin()
        .then((v) {
          if (mounted) setState(() => _esAdmin = v);
        })
        .catchError((Object e) {
          debugPrint('Error al revisar admin: $e');
          if (mounted) setState(() => _esAdmin = false);
        });
  }

  @override
  void dispose() {
    _ubicacionCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviarReporte() async {
    if (enviando) return;
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => enviando = true);
    try {
      await _repo.enviar(
        tipo: tipoReporte == 'Maltrato animal' ? 'maltrato' : 'abandono',
        especie: tipoAnimal ?? '',
        ubicacion: _ubicacionCtrl.text.trim(),
        descripcion: _descripcionCtrl.text.trim(),
        anonimo: anonimo,
      );
      if (!mounted) return;

      // Limpia el formulario
      _formKey.currentState!.reset();
      _ubicacionCtrl.clear();
      _descripcionCtrl.clear();
      setState(() {
        tipoReporte = 'Animal abandonado';
        tipoAnimal = null;
        anonimo = false;
      });
      messenger.showSnackBar(
        const SnackBar(
          content: Text('¡Gracias! Tu reporte fue enviado al refugio.'),
        ),
      );
    } catch (e) {
      debugPrint('Error al enviar reporte: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo enviar. Revisa tu conexión.')),
      );
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DestinationShell(
      titulo: 'reportar',
      tabActual: Pestana.reportar,
      onTabChanged: widget.onTabChanged,
      onFavoritos: widget.onFavoritos,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _encabezado(),
            // Admin: lista de todos los reportes.
            if (_esAdmin == true)
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 14, 18, 24),
                child: ReportesLista(esAdmin: true),
              )
            else if (_esAdmin == null)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cuéntanos qué viste. Revisaremos tu reporte lo antes posible.',
                        style: TextStyle(fontSize: 10, color: textoGris),
                      ),
                      const SizedBox(height: 12),

                      // Tipo de reporte
                      Row(
                        children: [
                          Expanded(
                            child: _OpcionReporte(
                              titulo: 'Animal abandonado',
                              icono: Icons.home_outlined,
                              seleccionado: tipoReporte == 'Animal abandonado',
                              onTap: () => setState(
                                () => tipoReporte = 'Animal abandonado',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _OpcionReporte(
                              titulo: 'Maltrato animal',
                              icono: Icons.warning_amber_rounded,
                              seleccionado: tipoReporte == 'Maltrato animal',
                              onTap: () => setState(
                                () => tipoReporte = 'Maltrato animal',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Ubicación (se escribe a mano)
                      _etiqueta('Ubicación'),
                      TextFormField(
                        controller: _ubicacionCtrl,
                        style: const TextStyle(fontSize: 12),
                        decoration: _decoracion(
                          'Calle, colonia o referencias',
                          sufijo: const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: Color(0xFF333333),
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Escribe la ubicación'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Tipo de animal: solo Perro o Gato
                      _etiqueta('Tipo de animal'),
                      DropdownButtonFormField<String>(
                        initialValue: tipoAnimal,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down, size: 22),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                        ),
                        decoration: _decoracion('Selecciona una opción'),
                        items: const [
                          DropdownMenuItem(
                            value: 'Perro',
                            child: Text('Perro'),
                          ),
                          DropdownMenuItem(value: 'Gato', child: Text('Gato')),
                        ],
                        onChanged: (v) => setState(() => tipoAnimal = v),
                        validator: (v) =>
                            v == null ? 'Selecciona el tipo de animal' : null,
                      ),
                      const SizedBox(height: 14),

                      // Descripción
                      _etiqueta('Descripción'),
                      TextFormField(
                        controller: _descripcionCtrl,
                        maxLines: 3,
                        style: const TextStyle(fontSize: 12),
                        decoration: _decoracion(
                          'Describe lo que viste, cuándo y en qué estado está…',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Escribe una descripción'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Agregar fotos o video
                      _botonFotos(),
                      const SizedBox(height: 14),

                      // Envío anónimo
                      GestureDetector(
                        onTap: () => setState(() => anonimo = !anonimo),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: Checkbox(
                                value: anonimo,
                                onChanged: (v) =>
                                    setState(() => anonimo = v ?? false),
                                activeColor: AppColors.primario,
                                side: BorderSide.none,
                                fillColor: WidgetStateProperty.resolveWith(
                                  (s) => s.contains(WidgetState.selected)
                                      ? AppColors.primario
                                      : const Color(0xFFE0E0E0),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Enviar reporte de forma anónima',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Botón enviar
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: enviando ? null : _enviarReporte,
                          icon: enviando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_outlined, size: 20),
                          label: Text(
                            enviando ? 'Enviando…' : 'Enviar reporte',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primario,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primario
                                .withValues(alpha: 0.6),
                            disabledForegroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Center(
                        child: Text(
                          'Si hay un riesgo inmediato para el animal, llama al 911.',
                          style: TextStyle(fontSize: 9, color: textoGris),
                        ),
                      ),
                      const SizedBox(height: 26),
                      _etiqueta('Mis reportes'),
                      const ReportesLista(esAdmin: false),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------- Bloque lavanda "AYÚDANOS A AYUDAR / Reportar" ----------
  Widget _encabezado() {
    return Container(
      width: double.infinity,
      color: AppColors.header,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AYÚDANOS A AYUDAR',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: textoGris,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Reportar',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Recuadro punteado "Agregar fotos o video" ----------
  Widget _botonFotos() {
    return GestureDetector(
      onTap: () {
        // Las fotos se agregarán más adelante.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agregar fotos estará disponible pronto.'),
          ),
        );
      },
      child: CustomPaint(
        painter: _BordePunteado(),
        child: const SizedBox(
          width: double.infinity,
          height: 70,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: 22,
                color: Color(0xFF333333),
              ),
              SizedBox(height: 4),
              Text(
                'Agregar fotos o video',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 2),
              Text(
                'Próximamente',
                style: TextStyle(fontSize: 8, color: textoGris),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _etiqueta(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  InputDecoration _decoracion(String hint, {Widget? sufijo}) {
    OutlineInputBorder borde(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: c, width: 0.9),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 10, color: Color(0xFF9A9A9A)),
      suffixIcon: sufijo,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      enabledBorder: borde(bordeCampo),
      focusedBorder: borde(moradoBorde),
      errorBorder: borde(Colors.red),
      focusedErrorBorder: borde(Colors.red),
    );
  }
}

// ---------- Tarjeta de opción (Animal abandonado / Maltrato animal) ----------
class _OpcionReporte extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final bool seleccionado;
  final VoidCallback onTap;

  const _OpcionReporte({
    required this.titulo,
    required this.icono,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 74,
        decoration: BoxDecoration(
          color: seleccionado ? _ReportarScreenState.moradoFondo : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: seleccionado
                ? _ReportarScreenState.moradoBorde
                : const Color(0xFFBDBDBD),
            width: seleccionado ? 1.3 : 0.8,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: seleccionado
                    ? AppColors.primario
                    : const Color(0xFFEDEDED),
                shape: BoxShape.circle,
                border: seleccionado
                    ? null
                    : Border.all(color: const Color(0xFF9D9D9D), width: 0.8),
              ),
              child: Icon(
                icono,
                size: 17,
                color: seleccionado ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              titulo,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Borde punteado del recuadro de fotos ----------
class _BordePunteado extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFAAAAAA)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      );

    for (final metrica in path.computeMetrics()) {
      double d = 0;
      while (d < metrica.length) {
        canvas.drawPath(metrica.extractPath(d, d + 4), paint);
        d += 7; // 4 de línea + 3 de espacio
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
