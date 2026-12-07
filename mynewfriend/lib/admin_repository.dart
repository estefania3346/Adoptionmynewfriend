import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'perfil_repository.dart';
import 'solicitudes_repository.dart';

export 'perfil_repository.dart' show PerfilUsuario;

/// Todo lo que solo puede hacer un admin.
/// Las reglas de Firestore también lo bloquean para usuarios normales.
class AdminRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _solicitudes =>
      _db.collection('solicitudes');

  /// true si el usuario actual tiene un documento en `admins/{uid}`.
  Future<bool> esAdmin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    final doc = await _db.collection('admins').doc(uid).get();
    return doc.exists;
  }

  /// Todas las solicitudes de todos los usuarios, las más nuevas primero.
  /// Ordena por un solo campo, así que no necesita índice compuesto.
  Stream<List<Solicitud>> todasLasSolicitudes() {
    return _solicitudes
        .orderBy('creadoEn', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((d) => Solicitud.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  /// Aprueba la solicitud y marca la mascota como 'en_proceso'
  /// para que nadie más la pueda pedir. Las dos cosas se guardan juntas.
  Future<void> aprobar(Solicitud s) async {
    final batch = _db.batch();
    batch.update(_solicitudes.doc(s.id), {
      'estado': 'aprobada',
      'revisadoPor': FirebaseAuth.instance.currentUser?.uid,
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    if (s.petId.isNotEmpty) {
      batch.update(_db.collection('pets').doc(s.petId), {
        'estado': 'en_proceso',
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Rechaza la solicitud. Si estaba aprobada, la mascota vuelve a 'disponible'.
  Future<void> rechazar(Solicitud s, String motivo) async {
    final batch = _db.batch();
    batch.update(_solicitudes.doc(s.id), {
      'estado': 'rechazada',
      'motivoRechazo': motivo,
      'revisadoPor': FirebaseAuth.instance.currentUser?.uid,
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    if (s.estado == 'aprobada' && s.petId.isNotEmpty) {
      batch.update(_db.collection('pets').doc(s.petId), {
        'estado': 'disponible',
        'actualizadoEn': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  /// Cuando la adopción se concreta: la mascota pasa a 'adoptado'.
  Future<void> marcarAdoptado(Solicitud s) async {
    await _db.collection('pets').doc(s.petId).update({
      'estado': 'adoptado',
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  /// Perfil del usuario que hizo la solicitud.
  Future<PerfilUsuario> perfilDe(String uid) async {
    final doc = await _db.collection('usuarios').doc(uid).get();
    return PerfilUsuario.fromMap(doc.data());
  }
}
