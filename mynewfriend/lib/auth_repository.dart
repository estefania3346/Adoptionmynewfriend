import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get usuarioActual => _auth.currentUser;
  Stream<User?> get cambiosDeSesion => _auth.authStateChanges();

  Future<void> registrar(String correo, String contrasena) async {
    await _auth.createUserWithEmailAndPassword(
      email: correo,
      password: contrasena,
    );
  }

  Future<void> iniciarSesion(String correo, String contrasena) async {
    await _auth.signInWithEmailAndPassword(email: correo, password: contrasena);
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  static String mensajeError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Este correo ya ha sido registrado';
      case 'invalid-email':
        return 'El correo que ingreso no es valido';
      case 'weak-password':
        return 'La contraseña es muy debil, debe tener al menos 6 caracteres';
      case 'user-not-found':
        return 'No se encontro un usuario con este correo';
      case 'wrong-password':
        return 'La contraseña es incorrecta';
      case 'invalid-credential':
        return 'El correo o la contraseña son incorrectos';
      case 'network-request-failed':
        return 'Sin conexion, intenta mas tarde';
      default:
        return 'Ocurrio un error fatal :(';
    }
  }
}
