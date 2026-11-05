import 'package:flutter/material.dart';
 
import 'core_theme.dart';
 
/// Pantalla principal / catálogo de mascotas.
/// Basada en el frame "Mainmenu/catalogo" del Figma.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
 
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
 
/// Datos de una mascota (por ahora locales, sin base de datos).
class _Mascota {
  final String nombre;
  final String especie; // 'Perro' o 'Gato'
  final String edad; // Texto que se muestra, ej. '2 años'
  final int edadMeses; // Para el filtro de edad
  final String tamano; // 'Pequeño', 'Mediano', 'Grande'
  final String sexo; // 'Hembra' o 'Macho'
  final String foto; // Ruta en la carpeta Imagenes
  bool favorito;
 
  _Mascota({
    required this.nombre,
    required this.especie,
    required this.edad,
    required this.edadMeses,
    required this.tamano,
    required this.sexo,
    required this.foto,
    this.favorito = false,
  });
}
 
class _HomeScreenState extends State<HomeScreen> {
  final List<_Mascota> _mascotas = [
    _Mascota(
      nombre: 'Canela',
      especie: 'Perro',
      edad: '2 años',
      edadMeses: 24,
      tamano: 'Mediano',
      sexo: 'Hembra',
      foto: 'Imagenes/canela.png',
    ),
    _Mascota(
      nombre: 'Michi',
      especie: 'Gato',
      edad: '1 año',
      edadMeses: 12,
      tamano: 'Pequeño',
      sexo: 'Hembra',
      foto: 'Imagenes/michi.png',
      favorito: true,
    ),
    _Mascota(
      nombre: 'Balam',
      especie: 'Perro',
      edad: '4 años',
      edadMeses: 48,
      tamano: 'Grande',
      sexo: 'Macho',
      foto: 'Imagenes/balam.png',
    ),
    _Mascota(
      nombre: 'Luna',
      especie: 'Gato',
      edad: '8 meses',
      edadMeses: 8,
      tamano: 'Pequeño',
      sexo: 'Hembra',
      foto: 'Imagenes/luna.png',
    ),
  ];
 
  String _busqueda = '';
  String _especie = 'Todos';
  String? _tamano;
  String? _sexo;
  String? _edad; // 'Cachorro' (menos de 1 año) o 'Adulto'
  int _tabActual = 0;
 
  List<_Mascota> get _filtradas {
    return _mascotas.where((m) {
      if (_busqueda.isNotEmpty &&
          !m.nombre.toLowerCase().contains(_busqueda.toLowerCase())) {
        return false;
      }
      if (_especie == 'Perros' && m.especie != 'Perro') return false;
      if (_especie == 'Gatos' && m.especie != 'Gato') return false;
      if (_tamano != null && m.tamano != _tamano) return false;
      if (_sexo != null && m.sexo != _sexo) return false;
      if (_edad == 'Cachorro' && m.edadMeses >= 12) return false;
      if (_edad == 'Adulto' && m.edadMeses < 12) return false;
      return true;
    }).toList();
  }
 
  @override
  Widget build(BuildContext context) {
    final lista = _filtradas;
 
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
            child: _BotonCircular(
              icono: Icons.favorite_border,
              onTap: () {
                // TODO: abrir la pantalla de favoritos
              },
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
        children: [
          // Buscador
          TextField(
            onChanged: (texto) => setState(() => _busqueda = texto),
            decoration: InputDecoration(
              hintText: 'Buscar por nombre…',
              hintStyle: const TextStyle(fontSize: 12, color: Color(0x80222222)),
              prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF555555)),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFA7A7A7), width: 0.8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.secundario),
              ),
            ),
          ),
          const SizedBox(height: 12),
 
          // Chips Todos / Perros / Gatos
          Row(
            children: ['Todos', 'Perros', 'Gatos'].map((opcion) {
              final activo = _especie == opcion;
              return Padding(
                padding: const EdgeInsets.only(right: 7),
                child: GestureDetector(
                  onTap: () => setState(() => _especie = opcion),
                  child: Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: activo ? AppColors.etiqueta : const Color(0xFFF4F4F4),
                      border: Border.all(
                        color: activo ? AppColors.etiqueta : const Color(0xFFAAAAAA),
                        width: 0.8,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    child: Text(
                      opcion,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: activo ? const Color(0xFF262626) : const Color(0xFF505050),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE1E1E1)),
          const SizedBox(height: 10),
 
          // Filtros Tamaño / Sexo / Edad
          Row(
            children: [
              _FiltroMenu(
                titulo: 'Tamaño',
                valor: _tamano,
                opciones: const ['Pequeño', 'Mediano', 'Grande'],
                onCambio: (v) => setState(() => _tamano = v),
              ),
              const SizedBox(width: 6),
              _FiltroMenu(
                titulo: 'Sexo',
                valor: _sexo,
                opciones: const ['Hembra', 'Macho'],
                onCambio: (v) => setState(() => _sexo = v),
              ),
              const SizedBox(width: 6),
              _FiltroMenu(
                titulo: 'Edad',
                valor: _edad,
                opciones: const ['Cachorro', 'Adulto'],
                onCambio: (v) => setState(() => _edad = v),
              ),
            ],
          ),
          const SizedBox(height: 14),
 
          // Título + número de resultados
          Row(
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
                '${lista.length} resultados',
                style: const TextStyle(fontSize: 9, color: AppColors.textoHint),
              ),
            ],
          ),
          const SizedBox(height: 12),
 
          // Cuadrícula de mascotas
          if (lista.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No hay mascotas con esos filtros',
                  style: TextStyle(color: AppColors.textosecundario),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: lista.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 158 / 179,
              ),
              itemBuilder: (context, i) {
                final m = lista[i];
                return _TarjetaMascota(
                  mascota: m,
                  onFavorito: () => setState(() => m.favorito = !m.favorito),
                  onTap: () {
                    // TODO: abrir el detalle de la mascota (pets_details_screen.dart)
                  },
                );
              },
            ),
        ],
      ),
 
      // Barra inferior
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabActual,
        onTap: (i) => setState(() => _tabActual = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFF8F8F8),
        selectedItemColor: AppColors.primario,
        unselectedItemColor: AppColors.deshabilitado,
        selectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.pets), label: 'Solicitudes'),
          BottomNavigationBarItem(icon: Icon(Icons.report_rounded), label: 'Reportar'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
 
/// Tarjeta de cada mascota en la cuadrícula.
class _TarjetaMascota extends StatelessWidget {
  final _Mascota mascota;
  final VoidCallback onFavorito;
  final VoidCallback onTap;
 
  const _TarjetaMascota({
    required this.mascota,
    required this.onFavorito,
    required this.onTap,
  });
 
  @override
  Widget build(BuildContext context) {
    final esHembra = mascota.sexo == 'Hembra';
 
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.borde, width: 0.8),
          borderRadius: BorderRadius.circular(AppRadius.tarjeta),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto + botón de favorito
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    mascota.foto,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: AppColors.placeholderImagen,
                      alignment: Alignment.center,
                      child: const Icon(Icons.pets, size: 40, color: Color(0xFFB9B9B9)),
                    ),
                  ),
                  Positioned(
                    top: 7,
                    right: 7,
                    child: _BotonCircular(
                      icono: mascota.favorito ? Icons.favorite : Icons.favorite_border,
                      colorIcono: mascota.favorito ? AppColors.primario : const Color(0xFF262626),
                      tamano: 27,
                      onTap: onFavorito,
                    ),
                  ),
                ],
              ),
            ),
            // Nombre, datos y sexo
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 6, 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mascota.nombre,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textoprincipal,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${mascota.especie} · ${mascota.edad} · ${mascota.tamano}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 8.5,
                            color: AppColors.textosecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    esHembra ? Icons.female : Icons.male,
                    size: 20,
                    color: esHembra ? AppColors.primario : AppColors.complemento,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
/// Botón redondo blanco con ícono (favoritos).
class _BotonCircular extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;
  final Color colorIcono;
  final double tamano;
 
  const _BotonCircular({
    required this.icono,
    required this.onTap,
    this.colorIcono = const Color(0xFF262626),
    this.tamano = 34,
  });
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F6F6),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF9D9D9D), width: 0.8),
        ),
        child: Icon(icono, size: tamano * 0.6, color: colorIcono),
      ),
    );
  }
}
 
/// Botón de filtro con menú desplegable (Tamaño, Sexo, Edad).
class _FiltroMenu extends StatelessWidget {
  final String titulo;
  final String? valor;
  final List<String> opciones;
  final ValueChanged<String?> onCambio;
 
  const _FiltroMenu({
    required this.titulo,
    required this.valor,
    required this.opciones,
    required this.onCambio,
  });
 
  @override
  Widget build(BuildContext context) {
    final activo = valor != null;
 
    return PopupMenuButton<String>(
      onSelected: (v) => onCambio(v == 'Todos' ? null : v),
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'Todos', child: Text('Todos')),
        ...opciones.map((o) => PopupMenuItem(value: o, child: Text(o))),
      ],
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
              valor ?? titulo,
              style: const TextStyle(fontSize: 9, color: Color(0xFF555555)),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, size: 14, color: Color(0xFF555555)),
          ],
        ),
      ),
    );
  }
}
