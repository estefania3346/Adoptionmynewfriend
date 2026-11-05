class Pet {
  final String nombre;
  final String especie; // 'Perro' o 'Gato'
  final String edad; // Texto que se muestra, ej. '2 años'
  final int edadMeses; // Para el filtro de edad
  final String tamano; // 'Pequeño', 'Mediano' o 'Grande'
  final String sexo; // 'Hembra' o 'Macho'
  final String rutaImagen;
  final bool vacunada;
  final bool esterilizada;
  final String historia;
  final List<String> temperamento;
 
  const Pet({
    required this.nombre,
    required this.especie,
    required this.edad,
    required this.edadMeses,
    required this.tamano,
    required this.sexo,
    required this.rutaImagen,
    required this.vacunada,
    required this.esterilizada,
    required this.historia,
    required this.temperamento,
  });
 
  bool get esHembra => sexo == 'Hembra';
}
 
const List<Pet> mascotasDemo = [
  Pet(
    nombre: 'Canela',
    especie: 'Perro',
    edad: '2 años',
    edadMeses: 24,
    tamano: 'Mediano',
    sexo: 'Hembra',
    rutaImagen: 'Imagenes/canela.png',
    vacunada: true,
    esterilizada: true,
    historia:
        'Canela fue rescatada cerca del centro de Pachuca. Es cariñosa, curiosa y está lista para crecer junto a una familia.',
    temperamento: ['Juguetona', 'Convive con niños'],
  ),
  Pet(
    nombre: 'Michi',
    especie: 'Gato',
    edad: '1 año',
    edadMeses: 12,
    tamano: 'Pequeño',
    sexo: 'Hembra',
    rutaImagen: 'Imagenes/michi.png',
    vacunada: true,
    esterilizada: false,
    historia:
        'Michi llegó al refugio siendo muy pequeña. Es tranquila, le encanta dormir al sol y busca un hogar calmado.',
    temperamento: ['Tranquila', 'Independiente'],
  ),
  Pet(
    nombre: 'Balam',
    especie: 'Perro',
    edad: '4 años',
    edadMeses: 48,
    tamano: 'Grande',
    sexo: 'Macho',
    rutaImagen: 'Imagenes/balam.png',
    vacunada: true,
    esterilizada: true,
    historia:
        'Balam fue encontrado en la carretera a Real del Monte. Es leal, protector y necesita espacio para correr.',
    temperamento: ['Leal', 'Activo'],
  ),
  Pet(
    nombre: 'Luna',
    especie: 'Gato',
    edad: '8 meses',
    edadMeses: 8,
    tamano: 'Pequeño',
    sexo: 'Hembra',
    rutaImagen: 'Imagenes/luna.png',
    vacunada: false,
    esterilizada: false,
    historia:
        'Luna fue rescatada junto a sus hermanos. Es muy juguetona y se lleva bien con otros gatos.',
    temperamento: ['Juguetona', 'Sociable'],
  ),
];
