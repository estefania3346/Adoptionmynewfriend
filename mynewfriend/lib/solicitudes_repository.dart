import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'pets_model.dart';

/// Una solicitud de adopción u hogar temporal guardada en Firestore.
///
/// Colección `solicitudes`, un documento por solicitud (ID automático):
/// usuarioId, usuarioCorreo, petId, petNombre, petFoto, petEspecie, petEdad,
/// petTamano, tipo ('adopcion' | 'hogar_temporal'),
/// estado ('pendiente' | 'aprobada' | 'rechazada' | 'cancelada'),
/// creadoEn y actualizadoEn.
class Solicitud {
  final String id;
  final String usuarioId;
  final String usuarioCorreo;
  final String petId;
  final String petNombre;
  final String petFoto;
  final String petEspecie;
  final String petEdad;
  final String petTamano;
  final String tipo;
  final String estado;
  final String motivoRechazo; // Lo llena el admin al rechazar
  final DateTime? fecha; // null un instante, mientras el servidor pone la hora

  const Solicitud({
    required this.id,
    required this.usuarioId,
    this.usuarioCorreo = '',
    required this.petId,
    required this.petNombre,
    required this.petFoto,
    required this.petEspecie,
    required this.petEdad,
    required this.petTamano,
    required this.tipo,
    required this.estado,
    this.motivoRechazo = '',
    required this.fecha,
  });

  factory Solicitud.fromMap(String id, Map<String, dynamic> data) {
    return Solicitud(
      id: id,
      usuarioId: data['usuarioId'] as String? ?? '',
      usuarioCorreo: data['usuarioCorreo'] as String? ?? '',
      petId: data['petId'] as String? ?? '',
      petNombre: data['petNombre'] as String? ?? 'Sin nombre',
      petFoto: data['petFoto'] as String? ?? '',
      petEspecie: data['petEspecie'] as String? ?? '',
      petEdad: data['petEdad'] as String? ?? '',
      petTamano: data['petTamano'] as String? ?? '',
      tipo: data['tipo'] as String? ?? 'adopcion',
      estado: data['estado'] as String? ?? 'pendiente',
      motivoRechazo: data['motivoRechazo'] as String? ?? '',
      fecha: (data['creadoEn'] as Timestamp?)?.toDate(),
    );
  }

  bool get esPendiente => estado == 'pendiente';

  /// Rechazadas y canceladas se muestran en rojo y se pueden borrar.
  bool get estaCerrada => estado == 'rechazada' || estado == 'cancelada';

  /// 'Adopción' o 'Hogar temporal', para mostrar en pantalla.
  String get tipoTexto =>
      tipo == 'hogar_temporal' ? 'Hogar temporal' : 'Adopción';

  /// 'Pendiente', 'Aprobada', 'Rechazada' o 'Cancelada'.
  String get estadoTexto =>
      estado.isEmpty ? '' : estado[0].toUpperCase() + estado.substring(1);

  /// Fecha como "28 oct 2026".
  String get fechaTexto {
    final f = fecha;
    if (f == null) return 'hace un momento';
    const meses = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    return '${f.day} ${meses[f.month - 1]} ${f.year}';
  }
}

/// Lee y escribe la colección `solicitudes` de Firestore.
class SolicitudesRepository {
  final CollectionReference<Map<String, dynamic>> _solicitudes =
      FirebaseFirestore.instance.collection('solicitudes');

  User get _usuario {
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) {
      throw StateError('Inicia sesión para enviar solicitudes');
    }
    return usuario;
  }

  /// Crea una solicitud en estado 'pendiente'.
  /// [tipo] es 'adopcion' o 'hogar_temporal'.
  /// Regresa false si el usuario ya tenía una solicitud activa igual.
  Future<bool> enviar(Pet mascota, String tipo) async {
    final usuario = _usuario;

    // Evita duplicados: mismo usuario + misma mascota + mismo tipo.
    final existentes = await _solicitudes
        .where('usuarioId', isEqualTo: usuario.uid)
        .where('petId', isEqualTo: mascota.id)
        .where('tipo', isEqualTo: tipo)
        .get();
    final yaActiva = existentes.docs.any((d) {
      final estado = d.data()['estado'];
      return estado == 'pendiente' || estado == 'aprobada';
    });
    if (yaActiva) return false;

    await _solicitudes.add({
      'usuarioId': usuario.uid,
      'usuarioCorreo': usuario.email ?? '',
      'petId': mascota.id,
      'petNombre': mascota.nombre,
      'petFoto': mascota.rutaImagen,
      'petEspecie': mascota.especie,
      'petEdad': mascota.edad,
      'petTamano': mascota.tamano,
      'tipo': tipo,
      'estado': 'pendiente',
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
    return true;
  }

  /// Solicitudes del usuario actual, las más nuevas primero.
  /// Es un Stream: la pantalla se actualiza sola cuando el admin las aprueba.
  /// Se ordenan aquí (no en Firestore) para no necesitar un índice compuesto.
  Stream<List<Solicitud>> misSolicitudes() {
    return _solicitudes
        .where('usuarioId', isEqualTo: _usuario.uid)
        .snapshots()
        .map((snapshot) {
          final lista = snapshot.docs
              .map((d) => Solicitud.fromMap(d.id, d.data()))
              .toList();
          final ahora = DateTime.now();
          lista.sort((a, b) => (b.fecha ?? ahora).compareTo(a.fecha ?? ahora));
          return lista;
        });
  }

  /// El usuario cancela una solicitud pendiente (se queda en rojo en su lista).
  Future<void> cancelar(String id) async {
    await _solicitudes.doc(id).update({
      'estado': 'cancelada',
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  /// Borra una solicitud cancelada o rechazada.
  Future<void> eliminar(String id) async {
    await _solicitudes.doc(id).delete();
  }
}
