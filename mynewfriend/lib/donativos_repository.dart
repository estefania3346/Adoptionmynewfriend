import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Un donativo registrado en Firestore (colección `donativos`).
///
/// tipo: 'material' | 'monetario' | 'en_persona'
/// estado: 'registrado' | 'recibido' | 'cancelado'
class Donativo {
  final String id;
  final String usuarioId;
  final String usuarioCorreo;
  final String tipo;
  final List<String> materiales; // material
  final String cantidadAproximada; // material
  final String notas; // material
  final double monto; // monetario y en_persona (pesos MXN)
  final DateTime? fechaVisita; // en_persona
  final String estado;
  final DateTime? fecha;

  const Donativo({
    required this.id,
    required this.usuarioId,
    required this.usuarioCorreo,
    required this.tipo,
    required this.materiales,
    required this.cantidadAproximada,
    required this.notas,
    required this.monto,
    required this.fechaVisita,
    required this.estado,
    required this.fecha,
  });

  factory Donativo.fromMap(String id, Map<String, dynamic> d) {
    return Donativo(
      id: id,
      usuarioId: d['usuarioId'] as String? ?? '',
      usuarioCorreo: d['usuarioCorreo'] as String? ?? '',
      tipo: d['tipo'] as String? ?? 'material',
      materiales: List<String>.from(d['materiales'] ?? const []),
      cantidadAproximada: d['cantidadAproximada'] as String? ?? '',
      notas: d['notas'] as String? ?? '',
      monto: (d['monto'] as num?)?.toDouble() ?? 0,
      fechaVisita: (d['fechaVisita'] as Timestamp?)?.toDate(),
      estado: d['estado'] as String? ?? 'registrado',
      fecha: (d['creadoEn'] as Timestamp?)?.toDate(),
    );
  }

  String get tipoTexto {
    switch (tipo) {
      case 'monetario':
        return 'Depósito';
      case 'en_persona':
        return 'En persona';
      default:
        return 'Material';
    }
  }

  String get estadoTexto =>
      estado.isEmpty ? '' : estado[0].toUpperCase() + estado.substring(1);

  /// Resumen de una línea: "Croquetas, Mantas · 2 bultos" o "$500".
  String get resumen {
    if (tipo == 'material') {
      final cosas = materiales.join(', ');
      return cantidadAproximada.isEmpty
          ? cosas
          : '$cosas · $cantidadAproximada';
    }
    final pesos = '\$${monto.toStringAsFixed(monto % 1 == 0 ? 0 : 2)}';
    if (tipo == 'en_persona' && fechaVisita != null) {
      return '$pesos · visita el ${_fechaCorta(fechaVisita!)}';
    }
    return pesos;
  }

  String get fechaTexto =>
      fecha == null ? 'hace un momento' : _fechaCorta(fecha!);

  static String _fechaCorta(DateTime f) {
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

/// Lee y escribe la colección `donativos`.
class DonativosRepository {
  final CollectionReference<Map<String, dynamic>> _donativos = FirebaseFirestore
      .instance
      .collection('donativos');

  User get _usuario {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) throw StateError('Inicia sesión para donar');
    return u;
  }

  /// Registra un donativo en estado 'registrado'.
  Future<void> registrar({
    required String tipo,
    List<String> materiales = const [],
    String cantidadAproximada = '',
    String notas = '',
    double monto = 0,
    DateTime? fechaVisita,
  }) async {
    final u = _usuario;
    await _donativos.add({
      'usuarioId': u.uid,
      'usuarioCorreo': u.email ?? '',
      'tipo': tipo,
      if (tipo == 'material') ...{
        'materiales': materiales,
        'cantidadAproximada': cantidadAproximada,
        'notas': notas,
      },
      if (tipo != 'material') 'monto': monto,
      if (fechaVisita != null) 'fechaVisita': Timestamp.fromDate(fechaVisita),
      'estado': 'registrado',
      'creadoEn': FieldValue.serverTimestamp(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  /// Donativos del usuario actual, los más nuevos primero (sin índice).
  Stream<List<Donativo>> misDonativos() {
    return _donativos
        .where('usuarioId', isEqualTo: _usuario.uid)
        .snapshots()
        .map((s) {
          final lista = s.docs
              .map((d) => Donativo.fromMap(d.id, d.data()))
              .toList();
          final ahora = DateTime.now();
          lista.sort((a, b) => (b.fecha ?? ahora).compareTo(a.fecha ?? ahora));
          return lista;
        });
  }

  /// Todos los donativos (solo admin), los más nuevos primero.
  Stream<List<Donativo>> todos() {
    return _donativos
        .orderBy('creadoEn', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => Donativo.fromMap(d.id, d.data())).toList(),
        );
  }

  /// El usuario cancela su donativo.
  Future<void> cancelar(String id) => _donativos.doc(id).update({
    'estado': 'cancelado',
    'actualizadoEn': FieldValue.serverTimestamp(),
  });

  /// El admin confirma que lo recibió.
  Future<void> marcarRecibido(String id) => _donativos.doc(id).update({
    'estado': 'recibido',
    'actualizadoEn': FieldValue.serverTimestamp(),
  });
}
