import 'package:flutter/material.dart';
 
import 'core_theme.dart';
import 'pets_model.dart';
 
/// Estructura compartida (header + barra inferior). Código que ya existía; no se cambió.
class DestinationShell extends StatelessWidget {
  final String titulo;
  final Widget body;
  final int tabActual;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;
 
  const DestinationShell({
    super.key,
    required this.titulo,
    required this.body,
    required this.tabActual,
    required this.onTabChanged,
    required this.onFavoritos,
  });
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Row(
          children: [
            const Icon(Icons.pets, color: AppColors.secundario, size: 22),
            const SizedBox(width: 8),
            Text(
              titulo,
              style: const TextStyle(
                color: AppColors.primario,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              tooltip: 'Favoritos',
              onPressed: onFavoritos,
              icon: const Icon(
                Icons.favorite_border,
                size: 20,
                color: Color(0xFF262626),
              ),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF6F6F6),
                side: const BorderSide(color: Color(0xFF9D9D9D), width: 0.8),
              ),
            ),
          ),
        ],
      ),
      body: body,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabActual,
        onTap: onTabChanged,
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFF8F8F8),
        selectedItemColor: AppColors.primario,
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
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
 
/// Datos de una solicitud enviada.
class Solicitud {
  final Pet mascota;
  final String tipo; // 'Adopción' o 'Hogar temporal'
  final String estado; // 'Pendiente', 'Aprobada' o 'Rechazada'
  final DateTime fecha;
 
  const Solicitud({
    required this.mascota,
    required this.tipo,
    required this.estado,
    required this.fecha,
  });
 
  /// Fecha como "28 oct 2026".
  String get fechaTexto {
    const meses = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
    ];
    return '${fecha.day} ${meses[fecha.month - 1]} ${fecha.year}';
  }
}
 
/// Lista de solicitudes compartida por toda la app (mientras esté abierta).
/// El detalle de la mascota agrega aquí y "Mis solicitudes" la muestra.
class SolicitudesGuardadas {
  static final List<Solicitud> lista = [];
 
  static void agregar(Pet mascota, String tipo) {
    final yaExiste = lista.any(
      (s) => s.mascota.nombre == mascota.nombre && s.tipo == tipo,
    );
    if (yaExiste) return;
    lista.insert(
      0,
      Solicitud(mascota: mascota, tipo: tipo, estado: 'Pendiente', fecha: DateTime.now()),
    );
  }
 
  static void quitar(Solicitud solicitud) => lista.remove(solicitud);
}
 
/// Pantalla "Mis solicitudes" (frame "solicitudes_enviadas" del Figma).
class SolicitudesScreen extends StatefulWidget {
  final ValueChanged<int> onTabChanged;
  final VoidCallback onFavoritos;
 
  const SolicitudesScreen({
    super.key,
    required this.onTabChanged,
    required this.onFavoritos,
  });
 
  @override
  State<SolicitudesScreen> createState() => _SolicitudesScreenState();
}
 
class _SolicitudesScreenState extends State<SolicitudesScreen> {
  String filtroSeleccionado = 'Todas';
 
  void quitar(Solicitud solicitud) {
    setState(() => SolicitudesGuardadas.quitar(solicitud));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Solicitud de ${solicitud.mascota.nombre} eliminada')),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    // where conserva solo las solicitudes del filtro elegido.
    final filtradas = SolicitudesGuardadas.lista.where((s) {
      if (filtroSeleccionado == 'Pendientes') return s.estado == 'Pendiente';
      if (filtroSeleccionado == 'Aprobadas') return s.estado == 'Aprobada';
      return true;
    }).toList();
 
    return DestinationShell(
      titulo: 'Mis solicitudes',
      tabActual: 1,
      onTabChanged: widget.onTabChanged,
      onFavoritos: widget.onFavoritos,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
        children: [
          // Filtros Todas / Pendientes / Aprobadas
          Row(
            children: ['Todas', 'Pendientes', 'Aprobadas'].map((opcion) {
              final activo = filtroSeleccionado == opcion;
              return Padding(
                padding: const EdgeInsets.only(right: 7),
                child: GestureDetector(
                  onTap: () => setState(() => filtroSeleccionado = opcion),
                  child: Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: activo ? AppColors.secundario : const Color(0xFFF4F4F4),
                      border: Border.all(
                        color: activo ? AppColors.secundario : const Color(0xFFAAAAAA),
                        width: 0.8,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      opcion,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: activo ? Colors.white : const Color(0xFF262626),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
 
          // Tarjetas de solicitudes
          if (filtradas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Aún no tienes solicitudes.\nEntra a una mascota y toca "Quiero adoptarla".',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textosecundario),
                ),
              ),
            )
          else
            ...filtradas.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SolicitudCard(solicitud: s, onQuitar: () => quitar(s)),
              ),
            ),
 
          // Aviso
          if (SolicitudesGuardadas.lista.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x99B6EAE8), // Turquesa al 60 %
                borderRadius: BorderRadius.circular(AppRadius.tarjeta),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.primario,
                    child: Icon(Icons.check, size: 16, color: Colors.white),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Te avisaremos cuando cambie el estado de tu solicitud.',
                      style: TextStyle(fontSize: 9, color: Color(0xFF606060)),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
 
/// Tarjeta de una solicitud: foto, nombre, datos, estado, fecha y botón para quitarla.
class _SolicitudCard extends StatelessWidget {
  final Solicitud solicitud;
  final VoidCallback onQuitar;
 
  const _SolicitudCard({required this.solicitud, required this.onQuitar});
 
  @override
  Widget build(BuildContext context) {
    final m = solicitud.mascota;
 
    // Colores del chip según el estado
    Color fondoEstado;
    Color textoEstado;
    switch (solicitud.estado) {
      case 'Aprobada':
        fondoEstado = const Color(0x384CAF50);
        textoEstado = const Color(0xFF2E7D32);
        break;
      case 'Rechazada':
        fondoEstado = const Color(0x26FF3D00);
        textoEstado = const Color(0xFFB3261E);
        break;
      default: // Pendiente
        fondoEstado = AppColors.acento;
        textoEstado = const Color(0xFF505050);
    }
 
    return Container(
      height: 103,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borde, width: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          SizedBox(
            width: 94,
            height: double.infinity,
            child: Image.asset(
              m.rutaImagen,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.placeholderImagen,
                child: const Icon(Icons.pets, color: Color(0xFFA8A8A8)),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.nombre,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textoprincipal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${m.especie} · ${m.edad} · ${m.tamano}',
                    style: const TextStyle(fontSize: 9, color: AppColors.textosecundario),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: fondoEstado,
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                        child: Text(
                          solicitud.estado,
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: textoEstado,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          solicitud.tipo.toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF777777),
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Enviada el ${solicitud.fechaTexto}',
                    style: const TextStyle(fontSize: 8, color: Color(0xFF777777)),
                  ),
                ],
              ),
            ),
          ),
          // Botón para quitar la solicitud
          IconButton(
            tooltip: 'Quitar solicitud',
            onPressed: onQuitar,
            icon: const Icon(Icons.close, size: 18, color: Color(0xFF777777)),
          ),
        ],
      ),
    );
  }
}

