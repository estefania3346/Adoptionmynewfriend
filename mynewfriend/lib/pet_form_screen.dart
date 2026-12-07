import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'pet_image.dart';
import 'pets_model.dart';
import 'pets_repository.dart';

/// Formulario del admin para crear o editar una mascota.
/// - Sin [mascota]: crea una nueva.
/// - Con [mascota]: edita esa.
/// Al guardar regresa `true` para que el catálogo se vuelva a cargar.
class PetFormScreen extends StatefulWidget {
  final Pet? mascota;

  const PetFormScreen({super.key, this.mascota});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  static const double _anchoMaximo = 720;
  static const int _palabrasMinimas = 40;
  static const int _temperamentosMinimos = 3;

  /// Sugerencias para tocar rápido; también se pueden escribir otras.
  static const List<String> _sugerencias = [
    'Juguetón',
    'Juguetona',
    'Cariñoso',
    'Cariñosa',
    'Tranquilo',
    'Tranquila',
    'Leal',
    'Protector',
    'Activo',
    'Enérgico',
    'Sociable',
    'Curioso',
    'Curiosa',
    'Independiente',
    'Tímido',
    'Tímida',
    'Convive con niños',
    'Convive con perros',
    'Convive con gatos',
  ];

  final _formKey = GlobalKey<FormState>();
  final _repo = PetRepository();

  late final TextEditingController _nombre;
  late final TextEditingController _edadTexto;
  late final TextEditingController _edadMeses;
  late final TextEditingController _foto;
  late final TextEditingController _historia;
  final _nuevoTemperamento = TextEditingController();

  late String especie;
  late String sexo;
  late String tamano;
  late String estado;
  late bool vacunado;
  late bool esterilizado;
  late List<String> temperamento;
  late Set<String> disponiblePara;

  /// Si el admin no ha escrito la edad a mano, se llena sola con los meses.
  late bool _edadTextoAutomatica;
  bool guardando = false;

  bool get esNueva => widget.mascota == null;

  @override
  void initState() {
    super.initState();
    final m = widget.mascota;
    _nombre = TextEditingController(text: m?.nombre ?? '');
    _edadTexto = TextEditingController(text: m?.edad ?? '');
    _edadMeses = TextEditingController(
      text: m == null ? '' : m.edadMeses.toString(),
    );
    _foto = TextEditingController(text: m?.rutaImagen ?? '');
    _historia = TextEditingController(text: m?.historia ?? '');
    especie = m?.especie == 'Gato' ? 'Gato' : 'Perro';
    sexo = m?.sexo == 'Macho' ? 'Macho' : 'Hembra';
    tamano = const ['Pequeño', 'Mediano', 'Grande'].contains(m?.tamano)
        ? m!.tamano
        : 'Mediano';
    estado = m?.estado ?? 'disponible';
    vacunado = m?.vacunada ?? false;
    esterilizado = m?.esterilizada ?? false;
    temperamento = List<String>.from(m?.temperamento ?? const []);
    disponiblePara = Set<String>.from(
      m?.disponiblePara ?? const ['adopcion', 'hogar_temporal'],
    );
    _edadTextoAutomatica = esNueva;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _edadTexto.dispose();
    _edadMeses.dispose();
    _foto.dispose();
    _historia.dispose();
    _nuevoTemperamento.dispose();
    super.dispose();
  }

  // ---------------- Ayudantes ----------------

  /// Acepta un link de Drive ("compartir") o el ID suelto y lo convierte
  /// al link directo que usa la app. Cualquier otro link se deja igual.
  static String linkDirecto(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return '';
    if (t.contains('drive.google.com') || t.contains('docs.google.com')) {
      final m =
          RegExp(r'/d/([\w-]+)').firstMatch(t) ??
          RegExp(r'[?&]id=([\w-]+)').firstMatch(t);
      if (m != null) return driveImagen(m.group(1)!);
    }
    // Solo el ID (sin http y sin espacios, como los de Drive).
    if (!t.startsWith('http') &&
        !t.contains('/') &&
        RegExp(r'^[\w-]{20,}$').hasMatch(t)) {
      return driveImagen(t);
    }
    return t;
  }

  /// 5 -> "5 meses", 12 -> "1 año", 18 -> "1 año y medio", 20 -> "1 año y 8 meses"
  static String textoEdad(int meses) {
    if (meses < 12) return meses == 1 ? '1 mes' : '$meses meses';
    final anios = meses ~/ 12;
    final resto = meses % 12;
    final a = anios == 1 ? '1 año' : '$anios años';
    if (resto == 0) return a;
    if (resto == 6) return '$a y medio';
    return resto == 1 ? '$a y 1 mes' : '$a y $resto meses';
  }

  int _contarPalabras(String t) =>
      t.trim().isEmpty ? 0 : t.trim().split(RegExp(r'\s+')).length;

  void _agregarTemperamento(String valor) {
    final t = valor.trim();
    if (t.isEmpty) return;
    final yaEsta = temperamento.any((x) => x.toLowerCase() == t.toLowerCase());
    setState(() {
      if (!yaEsta) temperamento.add(t);
      _nuevoTemperamento.clear();
    });
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  // ---------------- Guardar ----------------

  Future<void> _guardar() async {
    if (guardando) return;
    final valido = _formKey.currentState!.validate();
    if (!valido) {
      _aviso('Revisa los campos marcados en rojo.');
      return;
    }
    if (temperamento.length < _temperamentosMinimos) {
      _aviso('Agrega al menos $_temperamentosMinimos rasgos de temperamento.');
      return;
    }
    if (disponiblePara.isEmpty) {
      _aviso('Elige si está disponible para adopción, hogar temporal o ambos.');
      return;
    }

    final mascota = Pet(
      id: widget.mascota?.id ?? '',
      nombre: _nombre.text.trim(),
      especie: especie,
      edad: _edadTexto.text.trim(),
      edadMeses: int.parse(_edadMeses.text.trim()),
      tamano: tamano,
      sexo: sexo,
      rutaImagen: linkDirecto(_foto.text),
      vacunada: vacunado,
      esterilizada: esterilizado,
      historia: _historia.text.trim(),
      temperamento: temperamento,
      estado: estado,
      // Mismo orden siempre: adopcion, hogar_temporal
      disponiblePara: const [
        'adopcion',
        'hogar_temporal',
      ].where(disponiblePara.contains).toList(),
    );

    final navegador = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => guardando = true);
    try {
      if (esNueva) {
        await _repo.crearMascota(mascota);
      } else {
        await _repo.actualizarMascota(mascota);
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            esNueva
                ? '${mascota.nombre} se agregó al catálogo.'
                : 'Cambios de ${mascota.nombre} guardados.',
          ),
        ),
      );
      navegador.pop(true);
    } catch (e) {
      debugPrint('Error al guardar mascota: $e');
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar. Revisa tu conexión o que tu cuenta sea admin.',
          ),
        ),
      );
      if (mounted) setState(() => guardando = false);
    }
  }

  // ---------------- Pantalla ----------------

  @override
  Widget build(BuildContext context) {
    final palabras = _contarPalabras(_historia.text);

    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        elevation: 0,
        centerTitle: true,
        title: Text(
          esNueva ? 'Nueva mascota' : 'Editar ${widget.mascota!.nombre}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textoprincipal,
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _anchoMaximo),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                // ---------- Foto ----------
                _Seccion(
                  titulo: 'Foto',
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: PetImage(
                          ruta: linkDirecto(_foto.text),
                          tamanoIcono: 56,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _foto,
                      decoration: _decoracion(
                        'Link de Google Drive',
                        ayuda:
                            'Pega el link de "Compartir" (con acceso para '
                            'cualquier persona con el enlace).',
                        icono: Icons.link,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),

                // ---------- Datos básicos ----------
                _Seccion(
                  titulo: 'Datos básicos',
                  children: [
                    TextFormField(
                      controller: _nombre,
                      textCapitalization: TextCapitalization.words,
                      decoration: _decoracion('Nombre', icono: Icons.pets),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Escribe el nombre'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    _Opciones(
                      titulo: 'Especie',
                      opciones: const ['Perro', 'Gato'],
                      valor: especie,
                      onCambio: (v) => setState(() => especie = v),
                    ),
                    _Opciones(
                      titulo: 'Sexo',
                      opciones: const ['Hembra', 'Macho'],
                      valor: sexo,
                      onCambio: (v) => setState(() => sexo = v),
                    ),
                    _Opciones(
                      titulo: 'Tamaño',
                      opciones: const ['Pequeño', 'Mediano', 'Grande'],
                      valor: tamano,
                      onCambio: (v) => setState(() => tamano = v),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _edadMeses,
                            keyboardType: TextInputType.number,
                            decoration: _decoracion(
                              'Edad en meses',
                              ayuda: 'Para el filtro',
                            ),
                            onChanged: (v) {
                              final meses = int.tryParse(v.trim());
                              if (_edadTextoAutomatica && meses != null) {
                                setState(
                                  () => _edadTexto.text = textoEdad(meses),
                                );
                              }
                            },
                            validator: (v) {
                              final n = int.tryParse(v?.trim() ?? '');
                              if (n == null || n < 0) return 'Solo números';
                              if (n > 300) return 'Revisa la edad';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _edadTexto,
                            decoration: _decoracion(
                              'Edad que se muestra',
                              ayuda: 'Ej. "2 años"',
                            ),
                            onChanged: (_) => _edadTextoAutomatica = false,
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Escribe la edad'
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // ---------- Salud ----------
                _Seccion(
                  titulo: 'Salud',
                  children: [
                    _Interruptor(
                      texto: 'Vacunado',
                      icono: Icons.vaccines_outlined,
                      valor: vacunado,
                      onCambio: (v) => setState(() => vacunado = v),
                    ),
                    _Interruptor(
                      texto: 'Esterilizado',
                      icono: Icons.health_and_safety_outlined,
                      valor: esterilizado,
                      onCambio: (v) => setState(() => esterilizado = v),
                    ),
                  ],
                ),

                // ---------- Historia ----------
                _Seccion(
                  titulo: 'Historia',
                  children: [
                    TextFormField(
                      controller: _historia,
                      minLines: 4,
                      maxLines: 10,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _decoracion(
                        'Cómo llegó, cómo es y qué hogar busca',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) =>
                          _contarPalabras(v ?? '') < _palabrasMinimas
                          ? 'Mínimo $_palabrasMinimas palabras'
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '$palabras / $_palabrasMinimas palabras',
                        style: TextStyle(
                          fontSize: 11,
                          color: palabras >= _palabrasMinimas
                              ? const Color(0xFF2E7D32)
                              : AppColors.textosecundario,
                        ),
                      ),
                    ),
                  ],
                ),

                // ---------- Temperamento ----------
                _Seccion(
                  titulo: 'Temperamento',
                  subtitulo: 'Mínimo $_temperamentosMinimos',
                  children: [
                    if (temperamento.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final t in temperamento)
                            InputChip(
                              label: Text(t),
                              onDeleted: () =>
                                  setState(() => temperamento.remove(t)),
                              backgroundColor: AppColors.header,
                              side: BorderSide.none,
                            ),
                        ],
                      ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _nuevoTemperamento,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _decoracion(
                        'Escribe un rasgo y presiona Enter',
                        icono: Icons.add,
                      ),
                      onSubmitted: _agregarTemperamento,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Sugerencias',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textosecundario,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final s in _sugerencias)
                          if (!temperamento.contains(s))
                            ActionChip(
                              label: Text(
                                s,
                                style: const TextStyle(fontSize: 11),
                              ),
                              onPressed: () => _agregarTemperamento(s),
                              visualDensity: VisualDensity.compact,
                            ),
                      ],
                    ),
                  ],
                ),

                // ---------- Estado ----------
                _Seccion(
                  titulo: 'Estado en el refugio',
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: estado,
                      decoration: _decoracion('Estado'),
                      items: const [
                        DropdownMenuItem(
                          value: 'disponible',
                          child: Text('Disponible'),
                        ),
                        DropdownMenuItem(
                          value: 'en_proceso',
                          child: Text('En proceso de adopción'),
                        ),
                        DropdownMenuItem(
                          value: 'adoptado',
                          child: Text('Adoptado'),
                        ),
                      ],
                      onChanged: (v) =>
                          setState(() => estado = v ?? 'disponible'),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Disponible para',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textoprincipal,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        _chipDisponible('adopcion', 'Adopción'),
                        _chipDisponible('hogar_temporal', 'Hogar temporal'),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: guardando ? null : _guardar,
                    icon: guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(
                      guardando
                          ? 'Guardando…'
                          : (esNueva
                                ? 'Agregar al catálogo'
                                : 'Guardar cambios'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primario,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.primario.withValues(
                        alpha: 0.6,
                      ),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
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

  Widget _chipDisponible(String valor, String texto) {
    final activo = disponiblePara.contains(valor);
    return FilterChip(
      label: Text(texto),
      selected: activo,
      selectedColor: AppColors.header,
      checkmarkColor: AppColors.secundario,
      onSelected: (v) => setState(() {
        if (v) {
          disponiblePara.add(valor);
        } else {
          disponiblePara.remove(valor);
        }
      }),
    );
  }

  InputDecoration _decoracion(String texto, {String? ayuda, IconData? icono}) {
    OutlineInputBorder borde(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: c, width: 0.9),
    );
    return InputDecoration(
      labelText: texto,
      helperText: ayuda,
      helperMaxLines: 2,
      prefixIcon: icono == null ? null : Icon(icono, size: 20),
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: borde(const Color(0xFFB0B0B0)),
      focusedBorder: borde(AppColors.secundario),
      errorBorder: borde(Colors.red),
      focusedErrorBorder: borde(Colors.red),
    );
  }
}

/// Tarjeta blanca con un título.
class _Seccion extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final List<Widget> children;

  const _Seccion({
    required this.titulo,
    required this.children,
    this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE1E1E1), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secundario,
                ),
              ),
              if (subtitulo != null) ...[
                const SizedBox(width: 8),
                Text(
                  subtitulo!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textosecundario,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

/// Fila de opciones de una sola elección (Especie, Sexo, Tamaño).
class _Opciones extends StatelessWidget {
  final String titulo;
  final List<String> opciones;
  final String valor;
  final ValueChanged<String> onCambio;

  const _Opciones({
    required this.titulo,
    required this.opciones,
    required this.valor,
    required this.onCambio,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textoprincipal,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final o in opciones)
                ChoiceChip(
                  label: Text(o),
                  selected: valor == o,
                  showCheckmark: false,
                  selectedColor: AppColors.secundario,
                  labelStyle: TextStyle(
                    color: valor == o ? Colors.white : AppColors.textoprincipal,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => onCambio(o),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Interruptor extends StatelessWidget {
  final String texto;
  final IconData icono;
  final bool valor;
  final ValueChanged<bool> onCambio;

  const _Interruptor({
    required this.texto,
    required this.icono,
    required this.valor,
    required this.onCambio,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icono, color: AppColors.secundario),
      title: Text(texto, style: const TextStyle(fontSize: 14)),
      value: valor,
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.secundario,
      onChanged: onCambio,
    );
  }
}
