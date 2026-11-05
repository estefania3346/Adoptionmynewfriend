import 'package:flutter/material.dart';
 
import 'core_theme.dart';
import 'pets_model.dart';
import 'perfil_screen.dart';
import 'reportar_screen.dart';
import 'solicitudes_screen.dart';
 
/// Detalle de una mascota (frame "card_mascotas" del Figma).
class PetsDetailsScreen extends StatefulWidget {
  final Pet mascota;
  final bool esFavorito;
  final VoidCallback? onFavorito;
 
  const PetsDetailsScreen({
    super.key,
    required this.mascota,
    this.esFavorito = false,
    this.onFavorito,
  });
 
  @override
  State<PetsDetailsScreen> createState() => _PetsDetailsScreenState();
}
 
class _PetsDetailsScreenState extends State<PetsDetailsScreen> {
  late bool esFavorito = widget.esFavorito;
 
  void cambiarFavorito() {
    setState(() => esFavorito = !esFavorito);
    widget.onFavorito?.call(); // Avisa al catálogo para que también se actualice
  }
 
  // Se guarda el Navigator para poder cambiar de pantalla aunque esta ya se haya cerrado.
  late NavigatorState _navegador;
 
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navegador = Navigator.of(context);
  }
 
  /// Abre una pestaña de la barra de abajo (igual que en home_screen.dart).
  void _abrirPestana(int index) {
    switch (index) {
      case 0: // Inicio
        _navegador.popUntil((route) => route.isFirst);
        break;
      case 1:
        _navegador.pushReplacement(MaterialPageRoute<void>(
          builder: (_) => SolicitudesScreen(
            onTabChanged: _abrirPestana,
            onFavoritos: _irAlInicio,
          ),
        ));
        break;
      case 2:
        _navegador.pushReplacement(MaterialPageRoute<void>(
          builder: (_) => ReportarScreen(
            onTabChanged: _abrirPestana,
            onFavoritos: _irAlInicio,
          ),
        ));
        break;
      case 3:
        _navegador.pushReplacement(MaterialPageRoute<void>(
          builder: (_) => PerfilScreen(
            onTabChanged: _abrirPestana,
            onFavoritos: _irAlInicio,
          ),
        ));
        break;
    }
  }
 
  // Favoritos se abre desde el catálogo, así que regresa al inicio.
  void _irAlInicio() => _navegador.popUntil((route) => route.isFirst);
 
  /// Guarda la solicitud y muestra el aviso "¡Solicitud enviada!"
  /// (frame "card_mascotas_solicitud_enviada" del Figma).
  void enviarSolicitud(String tipo) {
    SolicitudesGuardadas.agregar(widget.mascota, tipo);
    final m = widget.mascota;
    final texto = tipo == 'Adopción'
        ? 'Recibimos tu solicitud para conocer a ${m.nombre}. Te avisaremos cuando sea revisada.'
        : 'Recibimos tu solicitud para dar hogar temporal a ${m.nombre}. Te avisaremos cuando sea revisada.';
 
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0x334CAF50),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.exito,
                  child: Icon(Icons.check, color: Colors.white, size: 28),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '¡Solicitud enviada!',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textoprincipal,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: Color(0xFF606060)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext); // Cierra el aviso
                    _abrirPestana(1); // Abre "Mis solicitudes"
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secundario,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  child: const Text(
                    'Ver mis solicitudes',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext); // Cierra el aviso
                  Navigator.pop(context); // Regresa al catálogo
                },
                child: const Text(
                  'Seguir viendo mascotas',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secundario,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    final m = widget.mascota;
    final pronombre = m.esHembra ? 'adoptarla' : 'adoptarlo';
 
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: _BotonCircular(
            icono: Icons.chevron_left,
            onTap: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          m.nombre,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textoprincipal,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _BotonCircular(
              icono: esFavorito ? Icons.favorite : Icons.favorite_border,
              colorIcono: esFavorito ? AppColors.primario : const Color(0xFF262626),
              onTap: cambiarFavorito,
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          // Foto (mismo tag Hero que la tarjeta del catálogo)
          Hero(
            tag: 'mascota-${m.nombre}',
            child: SizedBox(
              height: 290,
              width: double.infinity,
              child: Image.asset(
                m.rutaImagen,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.placeholderImagen,
                  alignment: Alignment.center,
                  child: const Icon(Icons.pets, size: 64, color: Color(0xFFA8A8A8)),
                ),
              ),
            ),
          ),
 
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 17, 19, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CONOCE A',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF777777),
                    letterSpacing: 0.72,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  m.nombre,
                  style: const TextStyle(fontSize: 25, color: AppColors.textoprincipal),
                ),
                const SizedBox(height: 15),
 
                // Etiquetas: sexo, edad, tamaño, vacunada, esterilizada
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _Etiqueta(texto: m.sexo, relleno: true),
                    _Etiqueta(texto: m.edad),
                    _Etiqueta(texto: m.tamano),
                    if (m.vacunada)
                      _Etiqueta(texto: m.esHembra ? 'Vacunada' : 'Vacunado', relleno: true),
                    if (m.esterilizada)
                      _Etiqueta(
                        texto: m.esHembra ? 'Esterilizada' : 'Esterilizado',
                        relleno: true,
                      ),
                  ],
                ),
                const SizedBox(height: 17),
 
                const Text(
                  'Su historia',
                  style: TextStyle(fontSize: 13, color: AppColors.textoprincipal),
                ),
                const SizedBox(height: 6),
                Text(
                  m.historia,
                  style: const TextStyle(fontSize: 10, height: 1.5, color: Color(0xFF606060)),
                ),
                const SizedBox(height: 17),
 
                const Text(
                  'Temperamento',
                  style: TextStyle(fontSize: 13, color: AppColors.textoprincipal),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: m.temperamento
                      .map((t) => _Etiqueta(texto: t, color: const Color(0xCCB6EAE8)))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
 
      // Botones fijos abajo
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: const BoxDecoration(
          color: Color(0xFFFAFAFA),
          border: Border(top: BorderSide(color: Color(0xFFC4C4C4), width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => enviarSolicitud('Adopción'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secundario,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quiero $pronombre',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 9),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => enviarSolicitud('Hogar temporal'),
                  icon: const Icon(Icons.home_outlined, size: 18),
                  label: const Text(
                    'Quiero dar hogar temporal',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secundario,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.secundario, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 
/// Etiqueta redonda (sexo, edad, temperamento, etc.).
class _Etiqueta extends StatelessWidget {
  final String texto;
  final bool relleno;
  final Color? color;
 
  const _Etiqueta({required this.texto, this.relleno = false, this.color});
 
  @override
  Widget build(BuildContext context) {
    final fondo = color ?? (relleno ? AppColors.acento : const Color(0xFFF4F4F4));
    final borde = color != null ? AppColors.etiqueta : AppColors.acento;
 
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fondo,
        border: Border.all(color: borde, width: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Color(0xFF505050),
        ),
      ),
    );
  }
}
 
/// Botón redondo con ícono (volver, favorito).
class _BotonCircular extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;
  final Color colorIcono;
 
  const _BotonCircular({
    required this.icono,
    required this.onTap,
    this.colorIcono = const Color(0xFF262626),
  });
 
  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFB9B9B9), width: 0.8),
          ),
          child: Icon(icono, size: 20, color: colorIcono),
        ),
      ),
    );
  }
}
