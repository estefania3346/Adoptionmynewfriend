import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'reportes_repository.dart';

/// Lista de reportes en vivo.
/// - Usuario: "Mis reportes", solo lectura con su estado y la nota del admin.
/// - Admin: todos los reportes, con filtros y menú para cambiar el estado.
class ReportesLista extends StatefulWidget {
  final bool esAdmin;

  const ReportesLista({super.key, required this.esAdmin});

  @override
  State<ReportesLista> createState() => _ReportesListaState();
}

class _ReportesListaState extends State<ReportesLista> {
  final ReportesRepository _repo = ReportesRepository();
  late final Stream<List<Reporte>> _stream = widget.esAdmin
      ? _repo.todos()
      : _repo.misReportes();

  String filtro = 'Pendientes';

  bool _pasaFiltro(Reporte r) {
    switch (filtro) {
      case 'Pendientes':
        return r.estado == 'nuevo' || r.estado == 'en_revision';
      case 'Atendidos':
        return r.estado == 'atendido';
      case 'Descartados':
        return r.estado == 'descartado';
      default:
        return true;
    }
  }

  Future<void> _accion(Future<void> Function() hacer, String ok) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await hacer();
      messenger.showSnackBar(SnackBar(content: Text(ok)));
    } catch (e) {
      debugPrint('Error en reporte: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo guardar. Intenta de nuevo.')),
      );
    }
  }

  /// Pide una nota opcional y cambia el estado.
  Future<void> _cambiarEstado(Reporte r, String estado) async {
    final ctrl = TextEditingController(text: r.notaAdmin);
    final nota = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Marcar como "${Reporte.estados[estado]}"'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Nota para el usuario (opcional)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (nota == null) return; // canceló
    await _accion(
      () => _repo.cambiarEstado(r.id, estado, nota: nota),
      'Reporte: ${Reporte.estados[estado]}',
    );
  }

  Future<void> _eliminar(Reporte r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar este reporte?'),
        content: const Text('No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Volver'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Color(0xFFB3261E)),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _accion(() => _repo.eliminar(r.id), 'Reporte eliminado');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Reporte>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          debugPrint('Error al leer reportes: ${snap.error}');
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'No se pudieron cargar los reportes.',
              textAlign: TextAlign.center,
            ),
          );
        }
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final todos = snap.data!;
        final lista = widget.esAdmin
            ? todos.where(_pasaFiltro).toList()
            : todos;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.esAdmin) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.header,
                  borderRadius: BorderRadius.circular(AppRadius.tarjeta),
                ),
                child: Text(
                  'Modo admin · '
                  '${todos.where((r) => r.estado == 'nuevo').length} nuevos · '
                  '${todos.where((r) => r.estado == 'en_revision').length} en revisión',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textoprincipal,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 4,
                children: ['Pendientes', 'Atendidos', 'Descartados', 'Todos']
                    .map((o) {
                      return ChoiceChip(
                        label: Text(o),
                        selected: filtro == o,
                        onSelected: (_) => setState(() => filtro = o),
                      );
                    })
                    .toList(),
              ),
              const SizedBox(height: 10),
            ],
            if (lista.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  widget.esAdmin
                      ? 'No hay reportes aquí.'
                      : 'Aún no has enviado reportes.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textosecundario,
                  ),
                ),
              ),
            for (final r in lista)
              _TarjetaReporte(
                reporte: r,
                esAdmin: widget.esAdmin,
                onEstado: (e) => _cambiarEstado(r, e),
                onEliminar: () => _eliminar(r),
              ),
          ],
        );
      },
    );
  }
}

class _TarjetaReporte extends StatelessWidget {
  final Reporte reporte;
  final bool esAdmin;
  final ValueChanged<String> onEstado;
  final VoidCallback onEliminar;

  const _TarjetaReporte({
    required this.reporte,
    required this.esAdmin,
    required this.onEstado,
    required this.onEliminar,
  });

  static Color colorDe(String estado) {
    switch (estado) {
      case 'atendido':
        return const Color(0xFF2E7D32);
      case 'descartado':
        return const Color(0xFF757575);
      case 'en_revision':
        return const Color(0xFF1565C0);
      default:
        return const Color(0xFFB3261E); // nuevo
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = reporte;
    final color = colorDe(r.estado);
    final quien = r.anonimo || r.usuarioCorreo.isEmpty
        ? 'Anónimo'
        : r.usuarioCorreo;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borde, width: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.header,
            child: Icon(
              r.tipo == 'maltrato'
                  ? Icons.warning_amber_rounded
                  : Icons.home_outlined,
              color: AppColors.secundario,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${r.tipoTexto} · ${r.especie}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textoprincipal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        r.estadoTexto,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textosecundario,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        r.ubicacion,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textoprincipal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  r.descripcion,
                  maxLines: esAdmin ? 6 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textosecundario,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  esAdmin ? '$quien · ${r.fechaTexto}' : r.fechaTexto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textosecundario,
                  ),
                ),
                if (r.notaAdmin.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.header,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Nota del refugio: ${r.notaAdmin}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textoprincipal,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (esAdmin)
            PopupMenuButton<String>(
              tooltip: 'Cambiar estado',
              icon: const Icon(Icons.more_vert),
              onSelected: (v) => v == 'eliminar' ? onEliminar() : onEstado(v),
              itemBuilder: (_) => [
                for (final e in Reporte.estados.entries)
                  if (e.key != r.estado)
                    PopupMenuItem(
                      value: e.key,
                      child: Text('Marcar: ${e.value}'),
                    ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'eliminar',
                  child: Text(
                    'Eliminar',
                    style: TextStyle(color: Color(0xFFB3261E)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
