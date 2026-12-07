import 'package:flutter/material.dart';

import 'admin_repository.dart';
import 'admin_solicitudes_view.dart';
import 'core_theme.dart';
import 'pet_image.dart';
import 'solicitudes_repository.dart';
import 'barra_navegacion.dart';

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
      bottomNavigationBar: BarraNavegacion(
        actual: tabActual,
        onTap: onTabChanged,
      ),
    );
  }
}

/// Pantalla "Mis solicitudes" (frame "solicitudes_enviadas" del Figma).
/// Lee las solicitudes del usuario desde Firestore y se actualiza sola.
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
  final SolicitudesRepository _repositorio = SolicitudesRepository();
  late final Stream<List<Solicitud>> _stream = _repositorio.misSolicitudes();
  String filtroSeleccionado = 'Todas';

  // Si la cuenta está en `admins`, se muestran las solicitudes de todos.
  bool? _esAdmin; // null mientras se revisa

  @override
  void initState() {
    super.initState();
    _revisarAdmin();
  }

  Future<void> _revisarAdmin() async {
    bool admin = false;
    try {
      admin = await AdminRepository().esAdmin();
    } catch (e) {
      debugPrint('Error al revisar admin: $e');
    }
    if (mounted) setState(() => _esAdmin = admin);
  }

  static const _filtros = ['Todas', 'Pendientes', 'Aprobadas', 'Canceladas'];

  void _mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Pendiente → se cancela (queda en rojo). Cancelada o rechazada → se borra.
  Future<void> _quitar(Solicitud s) async {
    final cancelar = s.esPendiente;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(cancelar ? '¿Cancelar solicitud?' : '¿Eliminar solicitud?'),
        content: Text(
          cancelar
              ? 'Tu solicitud para ${s.petNombre} quedará como cancelada.'
              : 'La solicitud de ${s.petNombre} se borrará de tu lista.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              cancelar ? 'Sí, cancelar' : 'Sí, eliminar',
              style: const TextStyle(color: Color(0xFFB3261E)),
            ),
          ),
        ],
      ),
    );
    if (confirmar != true) return;

    try {
      if (cancelar) {
        await _repositorio.cancelar(s.id);
        _mostrarSiMontado('Solicitud de ${s.petNombre} cancelada');
      } else {
        await _repositorio.eliminar(s.id);
        _mostrarSiMontado('Solicitud de ${s.petNombre} eliminada');
      }
    } catch (e) {
      debugPrint('Error al quitar solicitud: $e');
      _mostrarSiMontado('No se pudo actualizar. Revisa tu conexión.');
    }
  }

  void _mostrarSiMontado(String texto) {
    if (mounted) _mensaje(texto);
  }

  List<Solicitud> _filtrar(List<Solicitud> lista) {
    return lista.where((s) {
      switch (filtroSeleccionado) {
        case 'Pendientes':
          return s.estado == 'pendiente';
        case 'Aprobadas':
          return s.estado == 'aprobada';
        case 'Canceladas':
          return s.estaCerrada;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_esAdmin != false) {
      return DestinationShell(
        titulo: 'Solicitudes',
        tabActual: Pestana.solicitudes,
        onTabChanged: widget.onTabChanged,
        onFavoritos: widget.onFavoritos,
        body: _esAdmin == true
            ? const AdminSolicitudesView()
            : const Center(
                child: CircularProgressIndicator(color: AppColors.primario),
              ),
      );
    }

    return DestinationShell(
      titulo: 'Mis solicitudes',
      tabActual: 1,
      onTabChanged: widget.onTabChanged,
      onFavoritos: widget.onFavoritos,
      body: StreamBuilder<List<Solicitud>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Error al leer solicitudes: ${snapshot.error}');
            return const _Mensaje(
              icono: Icons.wifi_off,
              texto: 'No pudimos cargar tus solicitudes.\nRevisa tu conexión e intenta de nuevo.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primario),
            );
          }

          final todas = snapshot.data!;
          final filtradas = _filtrar(todas);

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            children: [
              // Filtros Todas / Pendientes / Aprobadas / Canceladas
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filtros.map((opcion) {
                    final activo = filtroSeleccionado == opcion;
                    return Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => filtroSeleccionado = opcion),
                        child: Container(
                          height: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: activo
                                ? AppColors.secundario
                                : const Color(0xFFF4F4F4),
                            border: Border.all(
                              color: activo
                                  ? AppColors.secundario
                                  : const Color(0xFFAAAAAA),
                              width: 0.8,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.chip),
                          ),
                          child: Text(
                            opcion,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: activo
                                  ? Colors.white
                                  : const Color(0xFF262626),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Tarjetas de solicitudes
              if (filtradas.isEmpty)
                _Mensaje(
                  icono: Icons.pets,
                  texto: todas.isEmpty
                      ? 'Aún no tienes solicitudes.\nEntra a una mascota y toca "Quiero adoptarla".'
                      : 'No tienes solicitudes en "$filtroSeleccionado".',
                )
              else
                ...filtradas.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SolicitudCard(
                      solicitud: s,
                      onQuitar: () => _quitar(s),
                    ),
                  ),
                ),

              // Aviso
              if (todas.isNotEmpty)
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
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF606060),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Mensaje centrado con ícono (lista vacía o error).
class _Mensaje extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Mensaje({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 40, color: AppColors.borde),
            const SizedBox(height: 10),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textosecundario,
              ),
            ),
          ],
        ),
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
    final s = solicitud;

    // Colores del chip según el estado
    Color fondoEstado;
    Color textoEstado;
    switch (s.estado) {
      case 'aprobada':
        fondoEstado = const Color(0x384CAF50);
        textoEstado = const Color(0xFF2E7D32);
        break;
      case 'rechazada':
      case 'cancelada':
        fondoEstado = const Color(0x26FF3D00);
        textoEstado = const Color(0xFFB3261E);
        break;
      default: // pendiente
        fondoEstado = AppColors.acento;
        textoEstado = const Color(0xFF505050);
    }

    final datos = [
      s.petEspecie,
      s.petEdad,
      s.petTamano,
    ].where((d) => d.isNotEmpty).join(' · ');

    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: s.estaCerrada ? const Color(0xFFFFF5F3) : Colors.white,
        border: Border.all(
          color: s.estaCerrada ? const Color(0x66FF3D00) : AppColors.borde,
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: double.infinity,
            child: PetImage(ruta: s.petFoto, tamanoIcono: 28),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.petNombre,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textoprincipal,
                    ),
                  ),
                  if (datos.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      datos,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textosecundario,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: fondoEstado,
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                        child: Text(
                          s.estadoTexto,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: textoEstado,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          s.tipoTexto.toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF777777),
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    s.estado == 'rechazada' && s.motivoRechazo.isNotEmpty
                        ? 'Motivo: ${s.motivoRechazo}'
                        : 'Enviada el ${s.fechaTexto}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color:
                          s.estado == 'rechazada' && s.motivoRechazo.isNotEmpty
                          ? const Color(0xFFB3261E)
                          : const Color(0xFF777777),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Pendiente: cancelar. Cancelada o rechazada: eliminar.
          // Aprobada: no se puede quitar desde aquí.
          if (s.esPendiente || s.estaCerrada)
            IconButton(
              tooltip: s.esPendiente
                  ? 'Cancelar solicitud'
                  : 'Eliminar solicitud',
              onPressed: onQuitar,
              icon: Icon(
                s.esPendiente ? Icons.close : Icons.delete_outline,
                size: 20,
                color: s.esPendiente
                    ? const Color(0xFF777777)
                    : const Color(0xFFB3261E),
              ),
            )
          else
            const SizedBox(width: 12),
        ],
      ),
    );
  }
}
