import 'package:flutter/material.dart';

import 'admin_repository.dart';
import 'pet_form_screen.dart';
import 'pet_image.dart';
import 'barra_navegacion.dart';
import 'core_theme.dart';
import 'donar_screen.dart';
import 'pets_model.dart';
import 'pets_repository.dart';
import 'perfil_screen.dart';
import 'reportar_screen.dart';
import 'solicitudes_repository.dart';
import 'solicitudes_screen.dart';

/// Ancho máximo del contenido. En web o tablet la pantalla se centra
/// en lugar de estirarse de orilla a orilla.
const double _anchoMaximo = 720;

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
  final SolicitudesRepository _solicitudes = SolicitudesRepository();
  bool enviando = false; // Evita mandar dos veces si tocan rápido el botón

  void cambiarFavorito() {
    setState(() => esFavorito = !esFavorito);
    widget.onFavorito
        ?.call(); // Avisa al catálogo para que también se actualice
  }

  // Se guarda el Navigator para poder cambiar de pantalla aunque esta ya se haya cerrado.
  late NavigatorState _navegador;

  // El admin ve los botones Editar y Eliminar.
  bool esAdmin = false;

  @override
  void initState() {
    super.initState();
    AdminRepository()
        .esAdmin()
        .then((v) {
          if (mounted) setState(() => esAdmin = v);
        })
        .catchError((Object e) {
          debugPrint('Error al revisar admin: $e');
        });
  }

  /// Abre el formulario con los datos de esta mascota.
  /// Si se guardó, regresa al catálogo para que se recargue.
  Future<void> _editar() async {
    final guardo = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PetFormScreen(mascota: widget.mascota)),
    );
    if (guardo == true && mounted) Navigator.pop(context, true);
  }

  /// Pide confirmación y borra la mascota de Firestore.
  Future<void> _eliminar() async {
    final m = widget.mascota;
    final confirmo = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('¿Eliminar a ${m.nombre}?'),
        content: const Text(
          'Se quita del catálogo y no se puede deshacer. '
          'Si ya fue adoptado, mejor edítalo y cambia su estado a "Adoptado".',
        ),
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
    if (confirmo != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await PetRepository().eliminarMascota(m.id);
      messenger.showSnackBar(
        SnackBar(content: Text('${m.nombre} se eliminó del catálogo.')),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Error al eliminar mascota: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar. Intenta de nuevo.')),
      );
    }
  }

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
        _navegador.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => SolicitudesScreen(
              onTabChanged: _abrirPestana,
              onFavoritos: _irAlInicio,
            ),
          ),
        );
        break;
      case 2:
        _navegador.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ReportarScreen(
              onTabChanged: _abrirPestana,
              onFavoritos: _irAlInicio,
            ),
          ),
        );
        break;
      case Pestana.donar:
        _navegador.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => DonarScreen(
              onTabChanged: _abrirPestana,
              onFavoritos: _irAlInicio,
            ),
          ),
        );
        break;
      case Pestana.perfil:
        _navegador.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PerfilScreen(
              onTabChanged: _abrirPestana,
              onFavoritos: _irAlInicio,
            ),
          ),
        );
        break;
    }
  }

  // Favoritos se abre desde el catálogo, así que regresa al inicio.
  void _irAlInicio() => _navegador.popUntil((route) => route.isFirst);

  /// Guarda la solicitud y muestra el aviso "¡Solicitud enviada!"
  /// (frame "card_mascotas_solicitud_enviada" del Figma).
  ///
  /// [tipo] es 'Adopción' o 'Hogar temporal'. Se guarda en Firestore.
  Future<void> enviarSolicitud(String tipo) async {
    final m = widget.mascota;
    if (enviando) return;
    setState(() => enviando = true);

    final bool creada;
    try {
      creada = await _solicitudes.enviar(
        m,
        tipo == 'Adopción' ? 'adopcion' : 'hogar_temporal',
      );
    } catch (e) {
      debugPrint('Error al enviar solicitud: $e');
      if (!mounted) return;
      setState(() => enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo enviar la solicitud. Revisa tu conexión.'),
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() => enviando = false);

    if (!creada) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Ya tienes una solicitud de ${tipo.toLowerCase()} para ${m.nombre}.',
          ),
          action: SnackBarAction(
            label: 'Ver',
            onPressed: () => _abrirPestana(1),
          ),
        ),
      );
      return;
    }

    final texto = tipo == 'Adopción'
        ? 'Recibimos tu solicitud para conocer a ${m.nombre}. Te avisaremos cuando sea revisada.'
        : 'Recibimos tu solicitud para dar hogar temporal a ${m.nombre}. Te avisaremos cuando sea revisada.';

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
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
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textoprincipal,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textosecundario,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 46,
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Text(
                      'Ver mis solicitudes',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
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
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secundario,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.mascota;
    final esHembra = m.esHembra;
    final pronombre = esHembra ? 'adoptarla' : 'adoptarlo';
    final estaDisponible = m.estado == 'disponible';
    final aceptaAdopcion = m.disponiblePara.contains('adopcion');
    final aceptaTemporal = m.disponiblePara.contains('hogar_temporal');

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
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textoprincipal,
          ),
        ),
        actions: [
          if (esAdmin) ...[
            _BotonCircular(icono: Icons.edit_outlined, onTap: _editar),
            const SizedBox(width: 8),
            _BotonCircular(icono: Icons.delete_outline, onTap: _eliminar),
            const SizedBox(width: 8),
          ],
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: _BotonCircular(
              icono: esFavorito ? Icons.favorite : Icons.favorite_border,
              colorIcono: esFavorito
                  ? AppColors.primario
                  : const Color(0xFF262626),
              onTap: cambiarFavorito,
            ),
          ),
        ],
      ),
      body: _Centrado(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            // ---------- Foto ----------
            // AspectRatio mantiene la proporción (4:3 en celular, 16:9 en web),
            // así la foto ya no se ve estirada ni recortada de más.
            Hero(
              tag: 'mascota-${m.id}', // Debe ser igual al de home_screen.dart
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: LayoutBuilder(
                  builder: (context, constraints) => AspectRatio(
                    // Más panorámica en pantallas anchas para que no ocupe todo el alto.
                    aspectRatio: constraints.maxWidth > 520 ? 16 / 9 : 4 / 3,
                    child: PetImage(ruta: m.rutaImagen, tamanoIcono: 64),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // ---------- Nombre y estado ----------
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CONOCE A',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textosecundario,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        m.nombre,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textoprincipal,
                        ),
                      ),
                    ],
                  ),
                ),
                _EstadoChip(estado: m.estado, esHembra: esHembra),
              ],
            ),
            const SizedBox(height: 18),

            // ---------- Datos ----------
            _Tarjeta(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // 2 columnas en celular, 3 en pantallas anchas.
                  final columnas = constraints.maxWidth > 520 ? 3 : 2;
                  const espacio = 12.0;
                  final anchoDato =
                      (constraints.maxWidth - espacio * (columnas - 1)) /
                      columnas;

                  final datos = <Widget>[
                    _Dato(
                      icono: Icons.pets,
                      titulo: 'Especie',
                      valor: m.especie,
                    ),
                    _Dato(
                      icono: esHembra ? Icons.female : Icons.male,
                      titulo: 'Sexo',
                      valor: m.sexo,
                    ),
                    _Dato(
                      icono: Icons.cake_outlined,
                      titulo: 'Edad',
                      valor: '${m.edad} · ${_etapa(m)}',
                    ),
                    _Dato(
                      icono: Icons.straighten,
                      titulo: 'Tamaño',
                      valor: m.tamano,
                    ),
                    _Dato(
                      icono: Icons.vaccines_outlined,
                      titulo: 'Vacunas',
                      valor: m.vacunada
                          ? (esHembra ? 'Vacunada' : 'Vacunado')
                          : 'Sin vacunar',
                      ok: m.vacunada,
                    ),
                    _Dato(
                      icono: Icons.health_and_safety_outlined,
                      titulo: 'Esterilización',
                      valor: m.esterilizada
                          ? (esHembra ? 'Esterilizada' : 'Esterilizado')
                          : 'Sin esterilizar',
                      ok: m.esterilizada,
                    ),
                  ];

                  return Wrap(
                    spacing: espacio,
                    runSpacing: espacio,
                    children: datos
                        .map((d) => SizedBox(width: anchoDato, child: d))
                        .toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // ---------- Disponible para ----------
            const _Subtitulo('Disponible para'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (aceptaAdopcion)
                  const _Etiqueta(
                    texto: 'Adopción',
                    icono: Icons.favorite_outline,
                    relleno: true,
                  ),
                if (aceptaTemporal)
                  const _Etiqueta(
                    texto: 'Hogar temporal',
                    icono: Icons.home_outlined,
                    relleno: true,
                  ),
              ],
            ),
            const SizedBox(height: 22),

            // ---------- Historia ----------
            const _Subtitulo('Su historia'),
            const SizedBox(height: 8),
            _Tarjeta(
              child: Text(
                m.historia.isEmpty
                    ? 'Pronto contaremos la historia de ${m.nombre}.'
                    : m.historia,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: Color(0xFF4A4A4A),
                ),
              ),
            ),
            const SizedBox(height: 22),

            // ---------- Temperamento ----------
            if (m.temperamento.isNotEmpty) ...[
              const _Subtitulo('Temperamento'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: m.temperamento
                    .map(
                      (t) =>
                          _Etiqueta(texto: t, color: const Color(0xCCB6EAE8)),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),

      // ---------- Botones fijos abajo ----------
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFFAFAFA),
          border: Border(top: BorderSide(color: Color(0xFFC4C4C4), width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: _Centrado(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: !estaDisponible
                  ? _AvisoNoDisponible(nombre: m.nombre, estado: m.estado)
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (aceptaAdopcion)
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: enviando
                                  ? null
                                  : () => enviarSolicitud('Adopción'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.secundario,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Quiero $pronombre',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  const Icon(Icons.arrow_forward, size: 18),
                                ],
                              ),
                            ),
                          ),
                        if (aceptaAdopcion && aceptaTemporal)
                          const SizedBox(height: 10),
                        if (aceptaTemporal)
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: enviando
                                  ? null
                                  : () => enviarSolicitud('Hogar temporal'),
                              icon: const Icon(Icons.home_outlined, size: 18),
                              label: const Text(
                                'Quiero dar hogar temporal',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.secundario,
                                backgroundColor: Colors.white,
                                side: const BorderSide(
                                  color: AppColors.secundario,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// "Cachorro" / "Gatito" si tiene menos de 12 meses, si no "Adulto".
  static String _etapa(Pet m) {
    if (m.edadMeses <= 0) return 'Edad aproximada';
    if (m.edadMeses < 12) return m.especie == 'Gato' ? 'Gatito' : 'Cachorro';
    if (m.edadMeses >= 84) return 'Senior';
    return 'Adulto';
  }
}

/// Centra el contenido y lo limita a [_anchoMaximo] en pantallas anchas.
class _Centrado extends StatelessWidget {
  final Widget child;

  const _Centrado({required this.child});

  @override
  Widget build(BuildContext context) {
    // heightFactor: 1 hace que solo ocupe el alto de su contenido
    // (necesario para la barra de botones de abajo).
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _anchoMaximo),
        child: child,
      ),
    );
  }
}

/// Caja blanca con borde suave para agrupar información.
class _Tarjeta extends StatelessWidget {
  final Widget child;

  const _Tarjeta({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tarjeta,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6E6E6)),
      ),
      child: child,
    );
  }
}

/// Título de cada sección (Su historia, Temperamento...).
class _Subtitulo extends StatelessWidget {
  final String texto;

  const _Subtitulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textoprincipal,
      ),
    );
  }
}

/// Un dato de la mascota con ícono: Especie, Sexo, Edad, etc.
/// Si [ok] es false (por ejemplo "Sin vacunar"), se pinta en rojo.
class _Dato extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String valor;
  final bool? ok;

  const _Dato({
    required this.icono,
    required this.titulo,
    required this.valor,
    this.ok,
  });

  @override
  Widget build(BuildContext context) {
    final colorIcono = ok == null
        ? AppColors.secundario
        : (ok! ? AppColors.exito : AppColors.error);
    final colorValor = ok == false ? AppColors.error : AppColors.textoprincipal;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colorIcono.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icono, size: 20, color: colorIcono),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textosecundario,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valor.isEmpty ? 'Sin dato' : valor,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorValor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Chip con el estado de la mascota: Disponible, En proceso o Adoptada.
class _EstadoChip extends StatelessWidget {
  final String estado;
  final bool esHembra;

  const _EstadoChip({required this.estado, required this.esHembra});

  @override
  Widget build(BuildContext context) {
    final (texto, color) = switch (estado) {
      'en_proceso' => ('En proceso', AppColors.acento),
      'adoptado' => (esHembra ? 'Adoptada' : 'Adoptado', AppColors.grisAzulado),
      _ => ('Disponible', AppColors.exito),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: color),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color == AppColors.acento ? const Color(0xFF8A6500) : color,
        ),
      ),
    );
  }
}

/// Se muestra en lugar de los botones cuando la mascota ya no está disponible.
class _AvisoNoDisponible extends StatelessWidget {
  final String nombre;
  final String estado;

  const _AvisoNoDisponible({required this.nombre, required this.estado});

  @override
  Widget build(BuildContext context) {
    final texto = estado == 'adoptado'
        ? '$nombre ya encontró un hogar.'
        : '$nombre ya tiene una solicitud en proceso.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lavanda,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.secundario),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textoprincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta redonda (temperamento, disponible para, etc.).
class _Etiqueta extends StatelessWidget {
  final String texto;
  final bool relleno;
  final Color? color;
  final IconData? icono;

  const _Etiqueta({
    required this.texto,
    this.relleno = false,
    this.color,
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    final fondo =
        color ?? (relleno ? AppColors.acento : const Color(0xFFF4F4F4));
    final borde = color != null ? AppColors.etiqueta : AppColors.acento;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: fondo,
        border: Border.all(color: borde, width: 0.8),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 15, color: const Color(0xFF404040)),
            const SizedBox(width: 5),
          ],
          Text(
            texto,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF404040),
            ),
          ),
        ],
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
          width: 36,
          height: 36,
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
