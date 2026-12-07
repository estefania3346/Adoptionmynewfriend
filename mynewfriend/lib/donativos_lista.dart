import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'donativos_repository.dart';

/// Lista de donativos. Con [esAdmin] muestra los de todos y el botón
/// "Recibido"; si no, solo los del usuario con el botón "Cancelar".
class DonativosLista extends StatefulWidget {
  final bool esAdmin;

  const DonativosLista({super.key, required this.esAdmin});

  @override
  State<DonativosLista> createState() => _DonativosListaState();
}

class _DonativosListaState extends State<DonativosLista> {
  final DonativosRepository _repo = DonativosRepository();
  late final Stream<List<Donativo>> _stream = widget.esAdmin
      ? _repo.todos()
      : _repo.misDonativos();
  String filtro = 'Todos';

  Future<void> _accion(Future<void> Function() accion, String exito) async {
    try {
      await accion();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(exito)));
      }
    } catch (e) {
      debugPrint('Error en donativo: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo guardar. Revisa tu conexión.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Donativo>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Error al leer donativos: ${snapshot.error}');
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No se pudieron cargar los donativos.'),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final todos = snapshot.data!;
        final lista = widget.esAdmin
            ? todos.where((d) {
                if (filtro == 'Por recibir') return d.estado == 'registrado';
                if (filtro == 'Recibidos') return d.estado == 'recibido';
                return true;
              }).toList()
            : todos;

        // Total de dinero recibido (solo admin).
        final totalRecibido = todos
            .where((d) => d.estado == 'recibido')
            .fold<double>(0, (t, d) => t + d.monto);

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
                  'Modo admin · ${todos.where((d) => d.estado == 'registrado').length} por recibir · '
                  '\$${totalRecibido.toStringAsFixed(0)} recibidos',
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
                children: ['Todos', 'Por recibir', 'Recibidos'].map((o) {
                  return ChoiceChip(
                    label: Text(o),
                    selected: filtro == o,
                    onSelected: (_) => setState(() => filtro = o),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
            ],
            if (lista.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  widget.esAdmin
                      ? 'No hay donativos aquí.'
                      : 'Aún no registras donativos.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textosecundario,
                  ),
                ),
              ),
            for (final d in lista)
              _TarjetaDonativo(
                donativo: d,
                esAdmin: widget.esAdmin,
                onCancelar: () =>
                    _accion(() => _repo.cancelar(d.id), 'Donativo cancelado'),
                onRecibido: () => _accion(
                  () => _repo.marcarRecibido(d.id),
                  'Donativo marcado como recibido',
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TarjetaDonativo extends StatelessWidget {
  final Donativo donativo;
  final bool esAdmin;
  final VoidCallback onCancelar;
  final VoidCallback onRecibido;

  const _TarjetaDonativo({
    required this.donativo,
    required this.esAdmin,
    required this.onCancelar,
    required this.onRecibido,
  });

  @override
  Widget build(BuildContext context) {
    final d = donativo;
    final IconData icono = d.tipo == 'material'
        ? Icons.inventory_2_outlined
        : (d.tipo == 'monetario'
              ? Icons.account_balance
              : Icons.payments_outlined);

    Color colorEstado;
    switch (d.estado) {
      case 'recibido':
        colorEstado = const Color(0xFF2E7D32);
        break;
      case 'cancelado':
        colorEstado = const Color(0xFFB3261E);
        break;
      default:
        colorEstado = const Color(0xFF8A6500);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.borde, width: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.tarjeta),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.header,
            child: Icon(icono, color: AppColors.secundario, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${d.tipoTexto} · ${d.estadoTexto}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: colorEstado,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  d.resumen,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textoprincipal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  esAdmin
                      ? '${d.usuarioCorreo} · ${d.fechaTexto}'
                      : d.fechaTexto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textosecundario,
                  ),
                ),
                if (esAdmin && d.notas.isNotEmpty)
                  Text(
                    'Notas: ${d.notas}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textosecundario,
                    ),
                  ),
              ],
            ),
          ),
          if (d.estado == 'registrado')
            TextButton(
              onPressed: esAdmin ? onRecibido : onCancelar,
              child: Text(
                esAdmin ? 'Recibido' : 'Cancelar',
                style: TextStyle(
                  color: esAdmin
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFB3261E),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
