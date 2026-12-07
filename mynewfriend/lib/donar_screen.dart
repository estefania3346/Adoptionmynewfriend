import 'package:flutter/material.dart';

import 'barra_navegacion.dart';
import 'admin_repository.dart';
import 'core_theme.dart';
import 'donativos_lista.dart';
import 'donativos_repository.dart';

/// Pantalla "Donar a mynewFriend".
/// Cambia según el tipo de donación: Material / Depósito / En persona.
/// Guarda cada donativo en Firestore (colección `donativos`).
/// El admin ve aquí la lista de todos los donativos recibidos.
class DonarScreen extends StatefulWidget {
  final int tabActual;
  final ValueChanged<int>? onTabChanged;
  final VoidCallback onFavoritos;

  const DonarScreen({
    super.key,
    this.tabActual = Pestana.donar,
    this.onTabChanged,
    required this.onFavoritos,
  });

  @override
  State<DonarScreen> createState() => _DonarScreenState();
}

class _DonarScreenState extends State<DonarScreen> {
  // Colores del diseño
  static const Color morado = Color(0xFF2E1A9E);
  static const Color moradoFondo = Color(0xFFE6E3F3);
  static const Color rosa = Color(0xFFE8336D);
  static const Color turquesa = Color(0xFFD3EEEC);
  static const Color amarillo = Color(0xFFFFC20E);
  static const Color textoGris = Color(0xFF6F6F6F);
  static const Color bordeCampo = Color(0xFF6E6E6E);

  // 0 = Material, 1 = Depósito, 2 = En persona
  int tipoDonacion = 0;

  // Material
  final List<String> opcionesMaterial = const [
    'Croquetas',
    'Mantas',
    'Medicinas',
    'Arena para gatos',
    'Juguetes',
    'Otro',
  ];
  final Set<String> materialSeleccionado = {'Croquetas', 'Mantas'};
  final _cantidadCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  // Monetario
  final _montoCtrl = TextEditingController(text: '500.00');
  DateTime? fechaVisita;

  static const String clabe = '0000 0000 0000 0000 00';

  final DonativosRepository _repo = DonativosRepository();
  bool guardando = false;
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

  /// Valida y guarda el donativo según el tipo elegido.
  Future<void> _registrar() async {
    final monto =
        double.tryParse(_montoCtrl.text.replaceAll(',', '').trim()) ?? 0;

    if (tipoDonacion == 0 && materialSeleccionado.isEmpty) {
      _confirmar('Elige al menos un material.');
      return;
    }
    if (tipoDonacion != 0 && monto <= 0) {
      _confirmar('Escribe un monto mayor a 0.');
      return;
    }
    if (tipoDonacion == 2 && fechaVisita == null) {
      _confirmar('Elige la fecha de tu visita.');
      return;
    }

    setState(() => guardando = true);
    try {
      await _repo.registrar(
        tipo: const ['material', 'monetario', 'en_persona'][tipoDonacion],
        materiales: materialSeleccionado.toList(),
        cantidadAproximada: _cantidadCtrl.text.trim(),
        notas: _notasCtrl.text.trim(),
        monto: monto,
        fechaVisita: tipoDonacion == 2 ? fechaVisita : null,
      );
      if (!mounted) return;
      setState(() {
        _cantidadCtrl.clear();
        _notasCtrl.clear();
        fechaVisita = null;
      });
      _confirmar('¡Gracias! Tu donativo quedó registrado.');
    } catch (e) {
      debugPrint('Error al registrar donativo: $e');
      if (mounted) _confirmar('No se pudo registrar. Revisa tu conexión.');
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  @override
  void dispose() {
    _cantidadCtrl.dispose();
    _notasCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  void _confirmar(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondo,
      body: Column(
        children: [
          _encabezado(),
          // Admin: lista de todos los donativos.
          if (_esAdmin == true)
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: DonativosLista(esAdmin: true),
              ),
            )
          else if (_esAdmin == null)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Elige cómo quieres ayudar a los animales rescatados.',
                      style: TextStyle(fontSize: 10, color: textoGris),
                    ),
                    const SizedBox(height: 12),
                    _etiqueta('Tipo de donación'),
                    _OpcionDonacion(
                      titulo: 'Material',
                      subtitulo: 'Croquetas, mantas, medicinas y más',
                      icono: Icons.inventory_2_outlined,
                      seleccionado: tipoDonacion == 0,
                      onTap: () => setState(() => tipoDonacion = 0),
                    ),
                    _OpcionDonacion(
                      titulo: 'Monetario · depósito',
                      subtitulo: 'Transferencia o depósito bancario',
                      icono: Icons.account_balance,
                      seleccionado: tipoDonacion == 1,
                      onTap: () => setState(() => tipoDonacion = 1),
                    ),
                    _OpcionDonacion(
                      titulo: 'Monetario · en persona',
                      subtitulo: 'Entrega tu donativo en el refugio',
                      icono: Icons.payments_outlined,
                      seleccionado: tipoDonacion == 2,
                      onTap: () => setState(() => tipoDonacion = 2),
                    ),
                    const SizedBox(height: 4),
                    // La parte de abajo cambia según la opción elegida
                    if (tipoDonacion == 0) _seccionMaterial(),
                    if (tipoDonacion == 1) _seccionDeposito(),
                    if (tipoDonacion == 2) _seccionEnPersona(),
                    const SizedBox(height: 26),
                    _etiqueta('Mis donativos'),
                    const DonativosLista(esAdmin: false),
                  ],
                ),
              ),
            ),
        ],
      ),
      // Barra inferior (igual que en BaseScreen)
      bottomNavigationBar: BarraNavegacion(
        actual: widget.tabActual,
        onTap: widget.onTabChanged,
      ),
    );
  }

  // ---------- Encabezado lavanda ----------
  Widget _encabezado() {
    return Container(
      color: AppColors.header,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Center(
                    child: GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Icon(
                          Icons.chevron_left,
                          size: 22,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Donar a mynewFriend',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Favoritos',
                      onPressed: widget.onFavoritos,
                      icon: const Icon(Icons.favorite_border),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey.shade300),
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

  // =====================================================
  //  1) MATERIAL
  // =====================================================
  Widget _seccionMaterial() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        _etiqueta('¿Qué vas a donar?'),
        Wrap(
          spacing: 7,
          runSpacing: 8,
          children: opcionesMaterial.map((opcion) {
            final activo = materialSeleccionado.contains(opcion);
            return GestureDetector(
              onTap: () => setState(() {
                activo
                    ? materialSeleccionado.remove(opcion)
                    : materialSeleccionado.add(opcion);
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: activo ? amarillo : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: amarillo, width: 1),
                ),
                child: Text(
                  opcion,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3A3A3A),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        _etiqueta('Cantidad aproximada'),
        TextField(
          controller: _cantidadCtrl,
          style: const TextStyle(fontSize: 12),
          decoration: _decoracion('Ej. 2 bultos de croquetas de 20 kg'),
        ),
        const SizedBox(height: 14),
        _etiqueta('Notas para el refugio (opcional)'),
        TextField(
          controller: _notasCtrl,
          maxLines: 3,
          style: const TextStyle(fontSize: 12),
          decoration: _decoracion('Ej. Puedo llevarlo el sábado por la mañana'),
        ),
        const SizedBox(height: 14),
        _botonPrincipal('Registrar donación', _registrar),
      ],
    );
  }

  // =====================================================
  //  2) MONETARIO · DEPÓSITO
  // =====================================================
  Widget _seccionDeposito() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          decoration: BoxDecoration(
            color: turquesa,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.account_balance, size: 17, color: morado),
                  SizedBox(width: 8),
                  Text(
                    'Datos para tu depósito',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _filaDato('Titular', 'ItiKaax A.C.'),
              _filaDato('Banco', 'Nombre del banco'),
              Row(
                children: [
                  const Text(
                    'CLABE',
                    style: TextStyle(fontSize: 10, color: textoGris),
                  ),
                  const Spacer(),
                  const Text(
                    clabe,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _etiqueta('Monto a donar'),
        _campoMonto(),
        const SizedBox(height: 12),
        // Montos rápidos
        Row(
          children: ['100', '200', '500', '1,000'].map((m) {
            final valor = '${m.replaceAll(',', '')}.00';
            final activo = _montoCtrl.text == valor;
            return Padding(
              padding: const EdgeInsets.only(right: 7),
              child: GestureDetector(
                onTap: () => setState(() => _montoCtrl.text = valor),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: activo ? morado : const Color(0xFFF1F1F1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: activo ? morado : const Color(0xFFAAAAAA),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    '\$$m',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: activo ? Colors.white : const Color(0xFF3A3A3A),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        // Subir comprobante (solo visual)
        GestureDetector(
          onTap: () =>
              _confirmar('Subir comprobante estará disponible pronto.'),
          child: CustomPaint(
            painter: _BordePunteado(),
            child: const SizedBox(
              width: double.infinity,
              height: 86,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.file_upload_outlined,
                    size: 24,
                    color: Color(0xFF333333),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Subir comprobante de depósito',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Foto o PDF · opcional',
                    style: TextStyle(fontSize: 8, color: textoGris),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _botonPrincipal('Confirmar donación', _registrar),
      ],
    );
  }

  // =====================================================
  //  3) MONETARIO · EN PERSONA
  // =====================================================
  Widget _seccionEnPersona() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: turquesa,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Entrega en el refugio',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.location_on, size: 17, color: morado),
                  SizedBox(width: 8),
                  Text(
                    'Refugio ItiKaax · Pachuca de Soto, Hgo.',
                    style: TextStyle(fontSize: 10, color: Color(0xFF4A4A4A)),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time_filled, size: 17, color: morado),
                  SizedBox(width: 8),
                  Text(
                    'Lunes a sábado · 10:00 a 17:00',
                    style: TextStyle(fontSize: 10, color: Color(0xFF4A4A4A)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _etiqueta('Monto aproximado'),
        _campoMonto(),
        const SizedBox(height: 14),
        _etiqueta('Fecha estimada de visita'),
        GestureDetector(
          onTap: () async {
            final hoy = DateTime.now();
            final elegida = await showDatePicker(
              context: context,
              initialDate: fechaVisita ?? hoy,
              firstDate: hoy,
              lastDate: hoy.add(const Duration(days: 90)),
            );
            if (elegida != null) setState(() => fechaVisita = elegida);
          },
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: bordeCampo, width: 0.9),
            ),
            child: Row(
              children: [
                Text(
                  fechaVisita == null
                      ? 'Selecciona una fecha'
                      : '${fechaVisita!.day.toString().padLeft(2, '0')}/'
                            '${fechaVisita!.month.toString().padLeft(2, '0')}/'
                            '${fechaVisita!.year}',
                  style: TextStyle(
                    fontSize: fechaVisita == null ? 10 : 12,
                    color: fechaVisita == null
                        ? const Color(0xFF9A9A9A)
                        : Colors.black,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.keyboard_arrow_down, size: 22),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Te entregaremos un comprobante de tu donativo.',
          style: TextStyle(fontSize: 8, color: textoGris),
        ),
        const SizedBox(height: 12),
        _botonPrincipal('Confirmar donación', _registrar),
      ],
    );
  }

  // ---------- Piezas reutilizables ----------
  Widget _etiqueta(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _filaDato(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            etiqueta,
            style: const TextStyle(fontSize: 10, color: textoGris),
          ),
          const Spacer(),
          Text(
            valor,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _campoMonto() {
    return TextField(
      controller: _montoCtrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 12),
      onChanged: (_) => setState(() {}), // actualiza los chips de monto
      decoration: _decoracion('0.00').copyWith(
        prefixText: '\$ ',
        prefixStyle: const TextStyle(fontSize: 12, color: Colors.black),
      ),
    );
  }

  Widget _botonPrincipal(String texto, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: guardando ? null : onPressed, // evita registrar dos veces
        icon: const Icon(Icons.favorite_border, size: 20),
        label: Text(
          guardando ? 'Guardando...' : texto,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: morado,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  InputDecoration _decoracion(String hint) {
    OutlineInputBorder borde(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: c, width: 0.9),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 10, color: Color(0xFF9A9A9A)),
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      enabledBorder: borde(bordeCampo),
      focusedBorder: borde(morado),
    );
  }
}

// ---------- Tarjeta de tipo de donación ----------
class _OpcionDonacion extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final bool seleccionado;
  final VoidCallback onTap;

  const _OpcionDonacion({
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 64,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: seleccionado ? _DonarScreenState.moradoFondo : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: seleccionado
                ? _DonarScreenState.morado
                : const Color(0xFFBDBDBD),
            width: seleccionado ? 1.5 : 0.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: seleccionado ? _DonarScreenState.rosa : Colors.white,
                shape: BoxShape.circle,
                border: seleccionado
                    ? null
                    : Border.all(color: const Color(0xFF9D9D9D), width: 0.8),
              ),
              child: Icon(
                icono,
                size: 20,
                color: seleccionado ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      fontSize: 9,
                      color: _DonarScreenState.textoGris,
                    ),
                  ),
                ],
              ),
            ),
            // Radio
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: seleccionado
                      ? _DonarScreenState.morado
                      : const Color(0xFF8A8A8A),
                  width: 1.5,
                ),
              ),
              child: seleccionado
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: _DonarScreenState.morado,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Borde punteado (Subir comprobante) ----------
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
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
