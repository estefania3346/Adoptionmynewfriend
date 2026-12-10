import 'dart:async';

import 'package:flutter/material.dart';

import 'admin_repository.dart';
import 'barra_navegacion.dart';
import 'core_theme.dart';
import 'pets_model.dart';
import 'pets_card.dart';
import 'pet_form_screen.dart';
import 'pets_details_screen.dart';
import 'donar_screen.dart';
import 'favoritos_screen.dart';
import 'perfil_screen.dart';
import 'reportar_screen.dart';
import 'solicitudes_screen.dart';
import 'pets_repository.dart';
import 'favoritos_repository.dart';

/// Catálogo de mascotas (frame "Mainmenu/catalogo" del Figma).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Conservan el texto escrito y las selecciones actuales del buscador y filtros.
  String textoBusqueda = '';
  // Todos / Perros / Gatos / Casos de éxito
  String especieSeleccionada = 'Todos';
  String tamanoSeleccionado = 'Todos';
  String sexoSeleccionado = 'Todos';
  String edadSeleccionada = 'Todas'; // Todas / Cachorro / Adulto

  // Ids de las mascotas favoritas del usuario (se guardan en Firestore).
  // Siempre es el mismo Set: se vacía y se vuelve a llenar, así
  // FavoritosScreen ve los cambios.
  final Set<String> favoritos = {};
  final FavoritosRepository _favoritosRepository = FavoritosRepository();
  StreamSubscription<Set<String>>? _favoritosSub;

  int tabActual = 0;

  // Mascotas cargadas desde Firestore.
  final PetRepository _petRepository = PetRepository();
  List<Pet> _mascotas = [];
  bool cargando = true;
  String? error;

  // Si la cuenta es admin se muestra el botón "+" para agregar mascotas.
  bool esAdmin = false;

  @override
  void initState() {
    super.initState();
    _cargarMascotas();
    _escucharFavoritos();
    AdminRepository()
        .esAdmin()
        .then((v) {
          if (mounted) setState(() => esAdmin = v);
        })
        .catchError((Object e) {
          debugPrint('Error al revisar admin: $e');
        });
  }

  /// Abre el formulario para una mascota nueva (solo admin).
  Future<void> _agregarMascota() async {
    final guardo = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const PetFormScreen()),
    );
    if (guardo == true) _cargarMascotas();
  }

  @override
  void dispose() {
    _favoritosSub?.cancel();
    super.dispose();
  }

  /// Lee los favoritos de Firestore y se actualiza en vivo.
  void _escucharFavoritos() {
    _favoritosSub = _favoritosRepository.misFavoritos().listen((ids) {
      if (!mounted) return;
      setState(() {
        favoritos
          ..clear()
          ..addAll(ids);
      });
    }, onError: (Object e) => debugPrint('Error al leer favoritos: $e'));
  }

  Future<void> _cargarMascotas() async {
    setState(() {
      cargando = true;
      error = null;
    });
    try {
      final mascotas = await _petRepository.obtenerMascotas();
      if (!mounted) return;
      setState(() => _mascotas = mascotas);
    } catch (e) {
      debugPrint('Error al cargar mascotas: $e');
      if (!mounted) return;
      setState(() => error = 'No se pudieron cargar las mascotas');
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  /// Agrega o quita una mascota (por su id) de favoritos.
  /// Cambia el corazón al instante y luego guarda en Firestore;
  /// si falla, lo regresa como estaba y avisa.
  Future<void> cambiarFavorito(String petId) async {
    final eraFavorito = favoritos.contains(petId);
    setState(() {
      if (eraFavorito) {
        favoritos.remove(petId);
      } else {
        favoritos.add(petId);
      }
    });

    try {
      if (eraFavorito) {
        await _favoritosRepository.quitar(petId);
      } else {
        await _favoritosRepository.agregar(petId);
      }
    } catch (e) {
      debugPrint('Error al guardar favorito: $e');
      if (!mounted) return;
      setState(() {
        if (eraFavorito) {
          favoritos.add(petId);
        } else {
          favoritos.remove(petId);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el favorito.')),
      );
    }
  }

  void _abrirFavoritos() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FavoritosScreen(
          mascotas: _mascotas,
          favoritos: favoritos,
          onFavorito: cambiarFavorito,
          onTabChanged: _cambiarPantalla,
        ),
      ),
    );
  }

  Widget _crearPantalla(int index) {
    switch (index) {
      case 1:
        return SolicitudesScreen(
          onTabChanged: _cambiarPantalla,
          onFavoritos: _abrirFavoritos,
        );
      case 2:
        return ReportarScreen(
          onTabChanged: _cambiarPantalla,
          onFavoritos: _abrirFavoritos,
        );
      case Pestana.donar:
        return DonarScreen(
          onTabChanged: _cambiarPantalla,
          onFavoritos: _abrirFavoritos,
        );
      case Pestana.perfil:
        return PerfilScreen(
          onTabChanged: _cambiarPantalla,
          onFavoritos: _abrirFavoritos,
        );
      default:
        return const HomeScreen();
    }
  }

  void _cambiarPantalla(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => _crearPantalla(index)),
    );
  }

  void _abrirPantallaDesdeInicio(int index) {
    if (index == 0) return;

    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _crearPantalla(index)));
  }

  /// Opción del chip que muestra solo las mascotas ya adoptadas.
  static const String casosExito = 'Casos de éxito';

  bool get _verCasosExito => especieSeleccionada == casosExito;

  /// Texto corto que aparece en la tarjeta de un caso de éxito.
  static String textoAdopcion(Pet m) {
    final adoptado = m.esHembra ? 'adoptada' : 'adoptado';
    final pronombre = m.esHembra ? 'la' : 'lo';
    return '¡Fue $adoptado y ya disfruta de su nuevo hogar con una familia '
        'que $pronombre quiere!';
  }

  /// Columnas de la cuadrícula según el ancho de la pantalla:
  /// celular 2, tableta 3, computadora 4.
  static int columnasPara(double ancho) {
    if (ancho >= 1024) return 4;
    if (ancho >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    // Las opciones salen de las mascotas cargadas.
    final tamanos = _mascotas.map((m) => m.tamano).toSet().toList()..sort();
    final sexos = _mascotas.map((m) => m.sexo).toSet().toList()..sort();

    // where conserva las mascotas que coinciden con la búsqueda y todos los filtros.
    final mascotasFiltradas = _mascotas.where((m) {
      // Los filtros normales solo muestran mascotas que siguen buscando
      // hogar; "Casos de éxito" muestra solo las adoptadas.
      final adoptada = m.estado == 'adoptado';
      if (_verCasosExito != adoptada) return false;

      final coincideBusqueda = m.nombre.toLowerCase().contains(
        textoBusqueda.toLowerCase(),
      );
      final coincideEspecie =
          especieSeleccionada == 'Todos' ||
          _verCasosExito ||
          (especieSeleccionada == 'Perros' && m.especie == 'Perro') ||
          (especieSeleccionada == 'Gatos' && m.especie == 'Gato');
      final coincideTamano =
          tamanoSeleccionado == 'Todos' || m.tamano == tamanoSeleccionado;
      final coincideSexo =
          sexoSeleccionado == 'Todos' || m.sexo == sexoSeleccionado;
      final coincideEdad =
          edadSeleccionada == 'Todas' ||
          (edadSeleccionada == 'Cachorro' && m.edadMeses < 12) ||
          (edadSeleccionada == 'Adulto' && m.edadMeses >= 12);

      return coincideBusqueda &&
          coincideEspecie &&
          coincideTamano &&
          coincideSexo &&
          coincideEdad;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.fondo,
      appBar: AppBar(
        backgroundColor: AppColors.header,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.pets, color: AppColors.secundario, size: 22),
            SizedBox(width: 8),
            Text(
              'mynewFriend',
              style: TextStyle(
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
              icon: const Icon(Icons.favorite_border, color: Color(0xFF262626)),
              style: IconButton.styleFrom(
                backgroundColor: const Color(0xFFF9F9F9),
                side: const BorderSide(color: Color(0xFFB9B9B9), width: 0.8),
              ),
              onPressed: _abrirFavoritos,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por nombre…',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0x80222222),
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 20,
                  color: Color(0xFF555555),
                ),
                suffixIcon: textoBusqueda.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () => setState(() => textoBusqueda = ''),
                      ),
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFFA7A7A7),
                    width: 0.8,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.secundario),
                ),
              ),
              onChanged: (valor) => setState(() => textoBusqueda = valor),
            ),
          ),

          // Chips Todos / Perros / Gatos y, a la derecha, Casos de éxito
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                // En pantallas angostas estos chips se deslizan de lado
                // para que "Casos de éxito" siempre quepa a la derecha.
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        'Todos',
                        'Perros',
                        'Gatos',
                      ].map(_chipEspecie).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                _chipEspecie(casosExito),
              ],
            ),
          ),
          const Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: Color(0xFFE1E1E1),
          ),

          // Filtros Tamaño / Sexo / Edad
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                _FiltroMenu(
                  titulo: 'Tamaño',
                  valor: tamanoSeleccionado,
                  opciones: ['Todos', ...tamanos],
                  onCambio: (v) => setState(() => tamanoSeleccionado = v),
                ),
                const SizedBox(width: 6),
                _FiltroMenu(
                  titulo: 'Sexo',
                  valor: sexoSeleccionado,
                  opciones: ['Todos', ...sexos],
                  onCambio: (v) => setState(() => sexoSeleccionado = v),
                ),
                const SizedBox(width: 6),
                _FiltroMenu(
                  titulo: 'Edad',
                  valor: edadSeleccionada,
                  opciones: const ['Todas', 'Cachorro', 'Adulto'],
                  onCambio: (v) => setState(() => edadSeleccionada = v),
                ),
              ],
            ),
          ),

          // Título + número de resultados
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _verCasosExito
                      ? 'Ya encontraron hogar'
                      : 'Compañeros esperando',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textoprincipal,
                  ),
                ),
                Text(
                  '${mascotasFiltradas.length} resultados',
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textoHint,
                  ),
                ),
              ],
            ),
          ),

          // Cargando / error / vacío / cuadrícula.
          Expanded(child: _contenido(mascotasFiltradas)),
        ],
      ),

      // Botón "+" solo para el admin
      floatingActionButton: esAdmin
          ? FloatingActionButton.extended(
              onPressed: _agregarMascota,
              backgroundColor: AppColors.primario,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Agregar'),
            )
          : null,

      // Barra inferior
      bottomNavigationBar: BarraNavegacion(
        actual: tabActual,
        onTap: _abrirPantallaDesdeInicio,
      ),
    );
  }

  /// Chip de los filtros de arriba (Todos / Perros / Gatos / Casos de éxito).
  Widget _chipEspecie(String opcion) {
    final activo = especieSeleccionada == opcion;
    final esCasos = opcion == casosExito;
    return Padding(
      padding: EdgeInsets.only(right: esCasos ? 0 : 7),
      child: ChoiceChip(
        label: Text(opcion),
        selected: activo,
        showCheckmark: false,
        onSelected: (_) => setState(() => especieSeleccionada = opcion),
        selectedColor: AppColors.etiqueta,
        backgroundColor: const Color(0xFFF4F4F4),
        labelStyle: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: activo ? const Color(0xFF262626) : const Color(0xFF505050),
        ),
        side: BorderSide(
          color: activo ? AppColors.etiqueta : const Color(0xFFAAAAAA),
          width: 0.8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _contenido(List<Pet> mascotasFiltradas) {
    if (cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!),
            TextButton(
              onPressed: _cargarMascotas,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (mascotasFiltradas.isEmpty) {
      return Center(
        child: Text(
          _verCasosExito
              ? 'Aún no hay casos de éxito.'
              : 'No se encontraron mascotas.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargarMascotas,
      child: LayoutBuilder(
        builder: (context, constraints) => GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnasPara(constraints.maxWidth),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 158 / 179,
          ),
          itemCount: mascotasFiltradas.length,
          itemBuilder: (context, index) {
            final mascota = mascotasFiltradas[index];
            return Hero(
              tag: 'mascota-${mascota.id}',
              child: PetCard(
                nombre: mascota.nombre,
                especie: mascota.especie,
                edad: mascota.edad,
                tamano: mascota.tamano,
                sexo: mascota.sexo,
                rutaImagen: mascota.rutaImagen,
                esFavorito: favoritos.contains(mascota.id),
                onFavorito: () => cambiarFavorito(mascota.id),
                textoAdopcion: _verCasosExito ? textoAdopcion(mascota) : null,
                onTap: () async {
                  // El detalle regresa true si el admin editó o borró la mascota.
                  final cambio = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PetsDetailsScreen(
                        mascota: mascota,
                        esFavorito: favoritos.contains(mascota.id),
                        onFavorito: () => cambiarFavorito(mascota.id),
                      ),
                    ),
                  );
                  if (cambio == true) _cargarMascotas();
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Botón de filtro con menú desplegable (Tamaño, Sexo, Edad).
class _FiltroMenu extends StatelessWidget {
  final String titulo;
  final String valor;
  final List<String> opciones;
  final ValueChanged<String> onCambio;

  const _FiltroMenu({
    required this.titulo,
    required this.valor,
    required this.opciones,
    required this.onCambio,
  });

  @override
  Widget build(BuildContext context) {
    // El primer elemento de opciones es "Todos"/"Todas" (sin filtro).
    final activo = valor != opciones.first;

    return PopupMenuButton<String>(
      onSelected: onCambio,
      itemBuilder: (context) =>
          opciones.map((o) => PopupMenuItem(value: o, child: Text(o))).toList(),
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: activo ? AppColors.etiqueta : Colors.transparent,
          border: Border.all(color: const Color(0xFFB7B7B7), width: 0.8),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              activo ? valor : titulo,
              style: const TextStyle(fontSize: 9, color: Color(0xFF555555)),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 14,
              color: Color(0xFF555555),
            ),
          ],
        ),
      ),
    );
  }
}
