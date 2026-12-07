import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Un reporte guardado en la colección `reportes`.
class Reporte {
  final String id;
  final String usuarioId;
  final String usuarioCorreo; // vacío si es anónimo
  final bool anonimo;
  final String tipo; // 'abandono' o 'maltrato'
  final String especie; // 'Perro' o 'Gato'
  final String ubicacion;
  final String descripcion;
  final String estado; // nuevo, en_revision, atendido, descartado
  final String notaAdmin;
  final DateTime? fecha;

  const Reporte({
    required this.id,
    required this.usuarioId,
    required this.usuarioCorreo,
    required this.anonimo,
    required this.tipo,
    required this.especie,
    required this.ubicacion,
    required this.descripcion,
    required this.estado,
    required this.notaAdmin,
    required this.fecha,
  });

  factory Reporte.fromMap(String id, Map<String, dynamic> d) {
    return Reporte(
      id: id,
      usuarioId: d['usuarioId'] as String? ?? '',
      usuarioCorreo: d['usuarioCorreo'] as String? ?? '',
      anonimo: d['anonimo'] as bool? ?? false,
      tipo: d['tipo'] as String? ?? 'abandono',
      especie: d['especie'] as String? ?? '',
      ubicacion: d['ubicacion'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      estado: d['estado'] as String? ?? 'nuevo',
      notaAdmin: d['notaAdmin'] as String? ?? '',
      fecha: (d['creadoEn'] as Timestamp?)?.toDate(),
    );
  }

  String get tipoTexto =>
      tipo == 'maltrato' ? 'Maltrato animal' : 'Animal abandonado';

  static const Map<String, String> estados = {
    'nuevo': 'Nuevo',
    'en_revision': 'En revisión',
    'atendido': 'Atendido',
    'descartado': 'Descartado',
  };

  String get estadoTexto => estados[estado] ?? estado;

  String get fechaTexto {
    if (fecha == null) return 'hace un momento';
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
    final f = fecha!;
    final min = f.minute.toString().padLeft(2, '0');
    return '${f.day} ${meses[f.month - 1]} ${f.year}, ${f.hour}:$min';
  }
}

/// Lee y escribe la colección `reportes`.
class ReportesRepository {
  final CollectionReference<Map<String, dynamic>> _reportes = FirebaseFirestore
      .instance
      .collection('reportes');

  User get _usuario {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) throw StateError('Inicia sesión para reportar');
    return u;
  }

  /// Guarda un reporte nuevo en estado 'nuevo'.
  /// Si es anónimo no se guarda el correo. El usuarioId sí se guarda
  /// porque las reglas lo piden y así el usuario ve sus propios reportes.
  Future<void> enviar({
    required String tipo,
    required String especie,
    required String ubicacion,
    required String descripcion,
    required bool anonimo,
  }) async {
    final u = _usuario;
    await _reportes.add({
      'usuarioId': u.uid,
      'usuarioCorreo': anonimo ? '' : (u.email ?? ''),
      'anonimo': anonimo,
      'tipo': tipo,
      'especie': especie,
      'ubicacion': ubicacion,
      'descripcion': descripcion,
      'fotos': <String>[], // para cuando agreguemos fotos
      'estado': 'nuevo',
      'notaAdmin': '',
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  /// Reportes del usuario actual, los más nuevos primero (sin índice).
  Stream<List<Reporte>> misReportes() {
    return _reportes
        .where('usuarioId', isEqualTo: _usuario.uid)
        .snapshots()
        .map((s) {
          final lista = s.docs
              .map((d) => Reporte.fromMap(d.id, d.data()))
              .toList();
          final ahora = DateTime.now();
          lista.sort((a, b) => (b.fecha ?? ahora).compareTo(a.fecha ?? ahora));
          return lista;
        });
  }

  /// Todos los reportes (solo admin), los más nuevos primero.
  Stream<List<Reporte>> todos() {
    return _reportes
        .orderBy('creadoEn', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => Reporte.fromMap(d.id, d.data())).toList(),
        );
  }

  /// El admin cambia el estado y, si quiere, deja una nota.
  Future<void> cambiarEstado(String id, String estado, {String? nota}) {
    return _reportes.doc(id).update({
      'estado': estado,
      'notaAdmin': ?nota,
      'revisadoPor': FirebaseAuth.instance.currentUser?.uid ?? '',
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  /// El admin borra un reporte (spam, duplicado...).
  Future<void> eliminar(String id) => _reportes.doc(id).delete();
}
