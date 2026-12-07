/// Modelo de mascota de mynewFriend.
///
/// Firestore guarda cada mascota en la colección `pets` con estos campos:
/// nombre, especie, sexo, edadTexto, edadMeses, tamano, vacunado,
/// esterilizado, historia, temperamento, foto, estado, disponiblePara,
/// creadoEn y actualizadoEn.
class Pet {
  final String id; // id del documento en Firestore
  final String nombre;
  final String especie; // 'Perro' o 'Gato'
  final String edad; // Texto que se muestra, ej. '2 años'
  final int edadMeses; // Para el filtro de edad
  final String tamano; // 'Pequeño', 'Mediano' o 'Grande'
  final String sexo; // 'Hembra' o 'Macho'
  final String rutaImagen; // Link directo a la foto (Drive) o ruta de asset
  final bool vacunada;
  final bool esterilizada;
  final String historia;
  final List<String> temperamento;
  final String estado; // 'disponible', 'en_proceso' o 'adoptado'
  final List<String> disponiblePara; // 'adopcion' y/o 'hogar_temporal'

  const Pet({
    required this.id,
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
    this.estado = 'disponible',
    this.disponiblePara = const ['adopcion', 'hogar_temporal'],
  });

  bool get esHembra => sexo == 'Hembra';

  /// Convierte la mascota a los campos que se guardan en Firestore.
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'especie': especie,
      'edadTexto': edad,
      'edadMeses': edadMeses,
      'tamano': tamano,
      'sexo': sexo,
      'foto': rutaImagen,
      'vacunado': vacunada,
      'esterilizado': esterilizada,
      'historia': historia,
      'temperamento': temperamento,
      'estado': estado,
      'disponiblePara': disponiblePara,
    };
  }

  /// Crea una mascota a partir de un documento de Firestore.
  factory Pet.fromMap(String id, Map<String, dynamic> data) {
    return Pet(
      id: id,
      nombre: data['nombre'] as String? ?? 'Sin nombre',
      especie: data['especie'] as String? ?? 'Otro',
      edad: data['edadTexto'] as String? ?? '',
      edadMeses: (data['edadMeses'] as num?)?.toInt() ?? 0,
      tamano: data['tamano'] as String? ?? '',
      sexo: data['sexo'] as String? ?? '',
      rutaImagen: data['foto'] as String? ?? '',
      vacunada: data['vacunado'] as bool? ?? false,
      esterilizada: data['esterilizado'] as bool? ?? false,
      historia: data['historia'] as String? ?? '',
      temperamento: List<String>.from(data['temperamento'] ?? const []),
      estado: data['estado'] as String? ?? 'disponible',
      disponiblePara: List<String>.from(
        data['disponiblePara'] ?? const ['adopcion', 'hogar_temporal'],
      ),
    );
  }
}

/// Convierte el ID de un archivo de Google Drive en un link directo a la imagen.
/// El archivo debe estar compartido como "Cualquier persona con el enlace".
String driveImagen(String fileId) =>
    'https://lh3.googleusercontent.com/d/$fileId';
