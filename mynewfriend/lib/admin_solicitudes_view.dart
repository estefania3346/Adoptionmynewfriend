import 'package:flutter/material.dart';

import 'admin_repository.dart';
import 'core_theme.dart';
import 'pet_image.dart';
import 'solicitudes_repository.dart';

/// Vista del admin dentro de "Solicitudes": ve las solicitudes de todos,
/// las aprueba o rechaza y consulta los datos de quien la envió.
class AdminSolicitudesView extends StatefulWidget {
  const AdminSolicitudesView({super.key});

  @override
  State<AdminSolicitudesView> createState() => _AdminSolicitudesViewState();
}

class _AdminSolicitudesViewState extends State<AdminSolicitudesView> {
  final AdminRepository _admin = AdminRepository();
  late final Stream<List<Solicitud>> _stream = _admin.todasLasSolicitudes();

  String filtro = 'Pendientes';
  static const _filtros = [
    'Pendientes',
    'Aprobadas',
    'Rechazadas',
    'Canceladas',
    'Todas',
  ];

  /// Ids de solicitudes que se están guardando (para desactivar sus botones).
  final Set<String> _guardando = {};

  List<Solicitud> _filtrar(List<Solicitud> lista) {
    switch (filtro) {
      case 'Pendientes':
        return lista.where((s) => s.estado == 'pendiente').toList();
      case 'Aprobadas':
        return lista.where((s) => s.estado == 'aprobada').toList();
      case 'Rechazadas':
        return lista.where((s) => s.estado == 'rechazada').toList();
      case 'Canceladas':
        return lista.where((s) => s.estado == 'cancelada').toList();
      default:
        return lista;
    }
  }

  void _mensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Ejecuta una acción del admin con su manejo de error.
  Future<void> _accion(
    Solicitud s,
    Future<void> Function() accion,
    String exito,
  ) async {
    setState(() => _guardando.add(s.id));
    try {
      await accion();
      _mensaje(exito);
    } catch (e) {
      debugPrint('Error en acción de admin: $e');
      _mensaje('No se pudo guardar. Revisa tu conexión y que seas admin.');
    } finally {
      if (mounted) setState(() => _guardando.remove(s.id));
    }
  }

  Future<void> _aprobar(Solicitud s) async {
    final ok = await _confirmar(
      titulo: '¿Aprobar solicitud?',
      texto:
          '${s.petNombre} pasará a "En proceso" y ya no recibirá nuevas solicitudes.',
      boton: 'Aprobar',
      color: AppColors.exito,
    );
    if (ok != true) return;
    await _accion(
      s,
      () => _admin.aprobar(s),
      'Solicitud de ${s.petNombre} aprobada',
    );
  }

  Future<void> _rechazar(Solicitud s) async {
    final motivo = await _pedirMotivo(s);
    if (motivo == null) return; // Canceló el diálogo
    await _accion(
      s,
      () => _admin.rechazar(s, motivo),
      'Solicitud de ${s.petNombre} rechazada',
    );
  }

  Future<void> _marcarAdoptado(Solicitud s) async {
    final ok = await _confirmar(
      titulo: '¿${s.petNombre} ya fue adoptado?',
      texto: 'Se marcará como adoptado y saldrá así en el catálogo.',
      boton: 'Sí, adoptado',
      color: AppColors.secundario,
    );
    if (ok != true) return;
    await _accion(
      s,
      () => _admin.marcarAdoptado(s),
      '${s.petNombre} marcado como adoptado',
    );
  }

  Future<bool?> _confirmar({
    required String titulo,
    required String texto,
    required String boton,
    required Color color,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(boton, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }

  /// Pide el motivo del rechazo. Regresa null si el admin cancela.
  Future<String?> _pedirMotivo(Solicitud s) async {
    final controlador = TextEditingController();
    final motivo = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Rechazar solicitud de ${s.petNombre}'),
        content: TextField(
          controller: controlador,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Motivo (opcional), lo verá el usuario',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controlador.text.trim()),
            child: const Text(
              'Rechazar',
              style: TextStyle(color: Color(0xFFB3261E)),
            ),
          ),
        ],
      ),
    );
    controlador.dispose();
    return motivo;
  }

  /// Hoja de abajo con los datos del usuario que envió la solicitud.
  void _verSolicitante(Solicitud s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => _PerfilSolicitante(
        solicitud: s,
        perfil: _admin.perfilDe(s.usuarioId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Solicitud>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Error al leer solicitudes (admin): ${snapshot.error}');
          return const _Aviso(
            icono: Icons.lock_outline,
            texto: 'No se pudieron cargar las solicitudes.\nRevisa tu conexión y que tu cuenta esté en "admins".',
          );
        }
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primario),
          );
        }

        final todas = snapshot.data!;
        final filtradas = _filtrar(todas);
        final pendientes = todas.where((s) => s.estado == 'pendiente').length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          children: [
            // Resumen
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.header,
                borderRadius: BorderRadius.circular(AppRadius.tarjeta),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: AppColors.secundario,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Modo admin · $pendientes pendiente${pendientes == 1 ? '' : 's'} de revisar',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textoprincipal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Filtros por estado
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filtros.map((opcion) {
                  final activo = filtro == opcion;
                  return Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: GestureDetector(
                      onTap: () => setState(() => filtro = opcion),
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

            if (filtradas.isEmpty)
              _Aviso(
                icono: Icons.inbox_outlined,
                texto: 'No hay solicitudes en "$filtro".',
              )
            else
              ...filtradas.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TarjetaAdmin(
                    solicitud: s,
                    guardando: _guardando.contains(s.id),
                    onAprobar: () => _aprobar(s),
                    onRechazar: () => _rechazar(s),
                    onAdoptado: () => _marcarAdoptado(s),
                    onVerSolicitante: () => _verSolicitante(s),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Tarjeta de una solicitud para el admin.
class _TarjetaAdmin extends StatelessWidget {
  final Solicitud solicitud;
  final bool guardando;
  final VoidCallback onAprobar;
  final VoidCallback onRechazar;
  final VoidCallback onAdoptado;
  final VoidCallback onVerSolicitante;

  const _TarjetaAdmin({
    required this.solicitud,
    required this.guardando,
    required this.onAprobar,
    required this.onRechazar,
    required this.onAdoptado,
    required this.onVerSolicitante,
  });

  @override
  Widget build(BuildContext context) {
    final s = solicitud;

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
      default:
        fondoEstado = AppColors.acento;
        textoEstado = const Color(0xFF505050);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borde, width: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 96,
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: double.infinity,
                  child: PetImage(ruta: s.petFoto, tamanoIcono: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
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
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: fondoEstado,
                              borderRadius: BorderRadius.circular(
                                AppRadius.chip,
                              ),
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
                      const SizedBox(height: 4),
                      Text(
                        '${s.usuarioCorreo.isEmpty ? 'Usuario' : s.usuarioCorreo} · ${s.fechaTexto}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textosecundario,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          if (s.estado == 'rechazada' && s.motivoRechazo.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: Text(
                'Motivo: ${s.motivoRechazo}',
                style: const TextStyle(fontSize: 12, color: Color(0xFFB3261E)),
              ),
            ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: guardando
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : Wrap(
                    alignment: WrapAlignment.end,
                    children: [
                      TextButton.icon(
                        onPressed: onVerSolicitante,
                        icon: const Icon(Icons.person_outline, size: 18),
                        label: const Text('Solicitante'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.secundario,
                        ),
                      ),
                      if (s.estado == 'pendiente' || s.estado == 'aprobada')
                        TextButton.icon(
                          onPressed: onRechazar,
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text('Rechazar'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFB3261E),
                          ),
                        ),
                      if (s.estado == 'pendiente')
                        TextButton.icon(
                          onPressed: onAprobar,
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Aprobar'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF2E7D32),
                          ),
                        ),
                      if (s.estado == 'aprobada' && s.tipo == 'adopcion')
                        TextButton.icon(
                          onPressed: onAdoptado,
                          icon: const Icon(Icons.home, size: 18),
                          label: const Text('Marcar adoptado'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.secundario,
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

/// Datos del usuario que envió la solicitud (se abre desde abajo).
class _PerfilSolicitante extends StatelessWidget {
  final Solicitud solicitud;
  final Future<PerfilUsuario> perfil;

  const _PerfilSolicitante({required this.solicitud, required this.perfil});

  String _siNo(bool? valor) => valor == null ? '' : (valor ? 'Sí' : 'No');

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: FutureBuilder<PerfilUsuario>(
          future: perfil,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Text('No se pudo cargar el perfil del usuario.'),
              );
            }

            final p = snapshot.data ?? const PerfilUsuario();
            final filas = <(String, String)>[
              ('Nombre', p.nombre),
              ('Correo', solicitud.usuarioCorreo),
              ('Teléfono', p.telefono),
              ('Colonia o municipio', p.coloniaMunicipio),
              ('Tipo de vivienda', p.tipoVivienda),
              ('¿Tiene mascotas?', _siNo(p.tieneMascotas)),
              ('Sus mascotas', p.mascotasActuales),
              ('Hogar temporal', _siNo(p.hogarTemporal)),
            ];

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Solicitante de ${solicitud.petNombre}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textoprincipal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${solicitud.tipoTexto} · enviada el ${solicitud.fechaTexto}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textosecundario,
                  ),
                ),
                const SizedBox(height: 14),
                if (p.estaVacio)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0x33FFC107),
                      borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                    ),
                    child: const Text(
                      'Este usuario todavía no completa su perfil. '
                      'Puedes contactarlo por correo.',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                for (final (titulo, valor) in filas)
                  if (valor.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 150,
                            child: Text(
                              titulo,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textosecundario,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              valor,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textoprincipal,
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
      ),
    );
  }
}

/// Mensaje centrado con ícono.
class _Aviso extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Aviso({required this.icono, required this.texto});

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
