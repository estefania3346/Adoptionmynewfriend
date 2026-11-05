import 'package:flutter/material.dart';

import 'core_theme.dart';
import 'pets_model.dart';
import 'pets_card.dart';
import 'pets_details_screen.dart';
import 'favoritos_screen.dart';
import 'perfil_screen.dart';
import 'reportar_screen.dart';
import 'solicitudes_screen.dart';

/// Catálogo de mascotas (frame "Mainmenu/catalogo" del Figma).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Conservan el texto escrito y las selecciones actuales del buscador y filtros.
  String textoBusqueda = '';
  String especieSeleccionada = 'Todos'; // Todos / Perros / Gatos
  String tamanoSeleccionado = 'Todos';
  String sexoSeleccionado = 'Todos';
  String edadSeleccionada = 'Todas'; // Todas / Cachorro / Adulto

  // Nombres de las mascotas marcadas como favoritas.
  final Set<String> favoritos = {'Michi'};

  void cambiarFavorito(String nombre) {
    setState(() {
      if (favoritos.contains(nombre)) {
        favoritos.remove(nombre);
      } else {
        favoritos.add(nombre);
      }
    });
  }

  void _abrirFavoritos() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            FavoritosScreen(favoritos: favoritos, onFavorito: cambiarFavorito),
      ),
    );
  }

  Widget _crearPantallaDestino(
    int index, {
    required ValueChanged<int> onTabChanged,
  }) {
    switch (index) {
      case 1:
        return SolicitudesScreen(
          onTabChanged: onTabChanged,
          onFavoritos: _abrirFavoritos,
        );
      case 2:
        return ReportarScreen(
          onTabChanged: onTabChanged,
          onFavoritos: _abrirFavoritos,
        );
      case 3:
        return PerfilScreen(
          onTabChanged: onTabChanged,
          onFavoritos: _abrirFavoritos,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _abrirDestinoDesdeInicio(int index) {
    if (index == 0) return;

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            _crearPantallaDestino(index, onTabChanged: _navegarDesdeDestino),
      ),
    );
  }

  void _navegarDesdeDestino(int index) {
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            _crearPantallaDestino(index, onTabChanged: _navegarDesdeDestino),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Las opciones salen del modelo para mantenerse alineadas con las mascotas disponibles.
    final tamanos = mascotasDemo.map((m) => m.tamano).toSet().toList()..sort();
    final sexos = mascotasDemo.map((m) => m.sexo).toSet().toList()..sort();

    // where conserva las mascotas que coinciden con la búsqueda y todos los filtros.
    final mascotasFiltradas = mascotasDemo.where((m) {
      final coincideBusqueda = m.nombre.toLowerCase().contains(
        textoBusqueda.toLowerCase(),
      );
      final coincideEspecie =
          especieSeleccionada == 'Todos' ||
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
      // Coloca el buscador y los filtros antes de la cuadrícula del catálogo.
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

          // Chips Todos / Perros / Gatos
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: ['Todos', 'Perros', 'Gatos'].map((opcion) {
                final activo = especieSeleccionada == opcion;
                return Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    label: Text(opcion),
                    selected: activo,
                    showCheckmark: false,
                    onSelected: (_) =>
                        setState(() => especieSeleccionada = opcion),
                    selectedColor: AppColors.etiqueta,
                    backgroundColor: const Color(0xFFF4F4F4),
                    labelStyle: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: activo
                          ? const Color(0xFF262626)
                          : const Color(0xFF505050),
                    ),
                    side: BorderSide(
                      color: activo
                          ? AppColors.etiqueta
                          : const Color(0xFFAAAAAA),
                      width: 0.8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }).toList(),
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
                const Text(
                  'Compañeros esperando',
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

          // La cuadrícula recibe únicamente las mascotas que pasaron where.
          Expanded(
            child: mascotasFiltradas.isEmpty
                ? const Center(child: Text('No se encontraron mascotas.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 158 / 179,
                        ),
                    itemCount: mascotasFiltradas.length,
                    itemBuilder: (context, index) {
                      final mascota = mascotasFiltradas[index];
                      return Hero(
                        tag: 'mascota-${mascota.nombre}',
                        child: PetCard(
                          nombre: mascota.nombre,
                          especie: mascota.especie,
                          edad: mascota.edad,
                          tamano: mascota.tamano,
                          sexo: mascota.sexo,
                          rutaImagen: mascota.rutaImagen,
                          esFavorito: favoritos.contains(mascota.nombre),
                          onFavorito: () => cambiarFavorito(mascota.nombre),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PetsDetailsScreen(
                                  mascota: mascota,
                                  esFavorito: favoritos.contains(
                                    mascota.nombre,
                                  ),
                                  onFavorito: () =>
                                      cambiarFavorito(mascota.nombre),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // Barra inferior
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: _abrirDestinoDesdeInicio,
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
