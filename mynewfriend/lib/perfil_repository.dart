import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Datos del perfil de un usuario (documento `usuarios/{uid}`).
/// Todos los campos son opcionales porque el perfil puede estar incompleto.
class PerfilUsuario {
  final String nombre;
  final String telefono;
  final String coloniaMunicipio;
  final String tipoVivienda;
  final bool? tieneMascotas;
  final String mascotasActuales;
  final bool? hogarTemporal;

  const PerfilUsuario({
    this.nombre = '',
    this.telefono = '',
    this.coloniaMunicipio = '',
    this.tipoVivienda = '',
    this.tieneMascotas,
    this.mascotasActuales = '',
    this.hogarTemporal,
  });

  factory PerfilUsuario.fromMap(Map<String, dynamic>? data) {
    if (data == null) return const PerfilUsuario();

    // mascotasActuales puede venir como texto o como lista de
    // {tipo, cantidad}; aquí se convierte a texto para mostrarlo.
    final mascotas = data['mascotasActuales'];
    String mascotasTexto = '';
    if (mascotas is String) {
      mascotasTexto = mascotas;
    } else if (mascotas is List) {
      mascotasTexto = mascotas
          .whereType<Map>()
          .map((m) => '${m['cantidad'] ?? ''} ${m['tipo'] ?? ''}'.trim())
          .where((t) => t.isNotEmpty)
          .join(', ');
    }

    return PerfilUsuario(
      nombre: data['nombre'] as String? ?? '',
      telefono: '${data['telefono'] ?? ''}', // por si se guardó como número
      coloniaMunicipio: data['coloniaMunicipio'] as String? ?? '',
      tipoVivienda: data['tipoVivienda'] as String? ?? '',
      tieneMascotas: data['tieneMascotas'] as bool?,
      mascotasActuales: mascotasTexto,
      hogarTemporal: data['hogarTemporal'] as bool?,
    );
  }

  /// Campos que se guardan en Firestore (sin tocar `favoritos`).
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'telefono': telefono,
      'coloniaMunicipio': coloniaMunicipio,
      'tipoVivienda': tipoVivienda,
      'tieneMascotas': tieneMascotas ?? false,
      'mascotasActuales': (tieneMascotas ?? false) ? mascotasActuales : '',
      'hogarTemporal': hogarTemporal ?? false,
    };
  }

  bool get estaVacio =>
      nombre.isEmpty &&
      telefono.isEmpty &&
      coloniaMunicipio.isEmpty &&
      tipoVivienda.isEmpty &&
      tieneMascotas == null &&
      hogarTemporal == null;
}

/// Lee y guarda el perfil del usuario en `usuarios/{uid}`.
class PerfilRepository {
  DocumentReference<Map<String, dynamic>>? get _doc {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('usuarios').doc(uid);
  }

  /// Perfil del usuario actual; se actualiza en vivo al guardar.
  Stream<PerfilUsuario> miPerfil() {
    final doc = _doc;
    if (doc == null) return Stream.value(const PerfilUsuario());
    return doc.snapshots().map((s) => PerfilUsuario.fromMap(s.data()));
  }

  /// Guarda el perfil. `merge: true` actualiza solo estos campos y
  /// deja intactos los demás (como el array `favoritos`).
  Future<void> guardar(PerfilUsuario perfil) async {
    final doc = _doc;
    if (doc == null) throw StateError('Inicia sesión para guardar tu perfil');
    await doc.set({
      ...perfil.toMap(),
      'correo': FirebaseAuth.instance.currentUser?.email ?? '',
      'actualizadoEn': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
