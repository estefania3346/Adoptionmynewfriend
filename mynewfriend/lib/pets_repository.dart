import 'package:cloud_firestore/cloud_firestore.dart';

import 'pets_model.dart';

/// Lee y escribe la colección `pets` en Firestore.
/// Leer es público; crear, editar y borrar solo lo permite el admin (reglas).
class PetRepository {
  final CollectionReference<Map<String, dynamic>> _pets = FirebaseFirestore
      .instance
      .collection('pets');

  Future<List<Pet>> obtenerMascotas() async {
    final snapshot = await _pets.orderBy('nombre').get();
    return snapshot.docs.map((doc) => Pet.fromMap(doc.id, doc.data())).toList();
  }

  /// Crea una mascota nueva y regresa su id.
  /// El id sale del nombre ("Don Gato" -> "don-gato"). Si ya existe,
  /// le agrega un número: "don-gato-2", "don-gato-3"...
  Future<String> crearMascota(Pet mascota) async {
    final base = idDesdeNombre(mascota.nombre);
    var id = base;
    var n = 2;
    while ((await _pets.doc(id).get()).exists) {
      id = '$base-$n';
      n++;
    }
    await _pets.doc(id).set({
      ...mascota.toMap(),
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    return id;
  }

  /// Guarda los cambios de una mascota que ya existe.
  Future<void> actualizarMascota(Pet mascota) async {
    await _pets.doc(mascota.id).update({
      ...mascota.toMap(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  Future<void> eliminarMascota(String id) async {
    await _pets.doc(id).delete();
  }

  /// "Señor Bigotes" -> "senor-bigotes"
  static String idDesdeNombre(String nombre) {
    const acentos = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    var s = nombre.trim().toLowerCase();
    acentos.forEach((k, v) => s = s.replaceAll(k, v));
    s = s
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return s.isEmpty ? 'mascota' : s;
  }
}
