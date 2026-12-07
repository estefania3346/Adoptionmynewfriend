import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Guarda los favoritos de cada usuario en Firestore.
///
/// Se guardan en el documento `usuarios/{uid}`, en el campo
/// `favoritos` (array de string con los ids de las mascotas).
class FavoritosRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Documento del usuario que inició sesión (null si no hay sesión).
  DocumentReference<Map<String, dynamic>>? get _docUsuario {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection('usuarios').doc(uid);
  }

  /// Ids de las mascotas favoritas. Se actualiza en vivo.
  Stream<Set<String>> misFavoritos() {
    final doc = _docUsuario;
    if (doc == null) return Stream.value(<String>{});
    return doc.snapshots().map((snapshot) {
      final lista = snapshot.data()?['favoritos'];
      return lista is List ? lista.whereType<String>().toSet() : <String>{};
    });
  }

  /// Agrega una mascota a favoritos.
  /// arrayUnion no duplica el id aunque se toque dos veces.
  Future<void> agregar(String petId) async {
    final doc = _docUsuario;
    if (doc == null) throw StateError('Inicia sesión para guardar favoritos');
    // merge: true crea el documento del usuario si todavía no existe,
    // sin borrar sus otros datos.
    await doc.set({
      'favoritos': FieldValue.arrayUnion([petId]),
      'actualizadoEn': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Quita una mascota de favoritos.
  Future<void> quitar(String petId) async {
    final doc = _docUsuario;
    if (doc == null) throw StateError('Inicia sesión para guardar favoritos');
    await doc.set({
      'favoritos': FieldValue.arrayRemove([petId]),
      'actualizadoEn': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
