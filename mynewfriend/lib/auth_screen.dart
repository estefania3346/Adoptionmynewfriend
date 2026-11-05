import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_repository.dart';
import 'core_theme.dart'; // AppColors, AppRadius, AppSpacing (ajusta la ruta si está en otra carpeta)
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<StatefulWidget> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthRepository _auth = AuthRepository();
  final TextEditingController _correoCtrl = TextEditingController();
  final TextEditingController _contrasenaCtrl = TextEditingController();

  bool esRegitro = false;
  bool cargando = false;
  bool _verContrasena = false;
  String? error;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _contrasenaCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final correo = _correoCtrl.text.trim();
    final contrasena = _contrasenaCtrl.text.trim();

    if (correo.isEmpty || contrasena.isEmpty) {
      setState(() => error = 'Escribe tu correo y contraseña');
      return;
    }

    setState(() {
      cargando = true;
      error = null;
    });
    try {
      if (esRegitro) {
        await _auth.registrar(correo, contrasena);
      } else {
        await _auth.iniciarSesion(correo, contrasena);
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => error = AuthRepository.mensajeError(e));
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  void _cambiarModo() {
    setState(() {
      esRegitro = !esRegitro;
      error = null;
    });
  }

  Widget _etiqueta(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm - 2),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          texto,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textoprincipal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Igual que en Figma: el botón principal cambia según el modo y el
    // secundario sirve para cambiar de pantalla (Iniciar sesión <-> Registrarme).
    final textoPrincipal = esRegitro ? 'Registrarme' : 'Iniciar Sesión';
    final textoSecundario = esRegitro ? 'Iniciar Sesión' : 'Registrarme';

    return Scaffold(
      backgroundColor: AppColors.fondoLila, // fondo de inicio de sesión (Figma)
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 39,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              children: [
                Text(
                  esRegitro ? 'Crear cuenta' : 'Iniciar sesión',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textoprincipal,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Image.asset(
                  'Imagenes/logo.png',
                  width: 140,
                  height: 140,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: AppSpacing.lg),

                // Campo correo (bordes, relleno y hint vienen del tema)
                _etiqueta('Correo electrónico'),
                TextField(
                  controller: _correoCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'example@example.com',
                    suffixIcon: Icon(
                      Icons.mail_outline,
                      color: AppColors.textoprincipal,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Campo contraseña
                _etiqueta('Contraseña'),
                TextField(
                  controller: _contrasenaCtrl,
                  obscureText: !_verContrasena,
                  decoration: InputDecoration(
                    hintText: '*********',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _verContrasena
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textoprincipal,
                      ),
                      onPressed: () =>
                          setState(() => _verContrasena = !_verContrasena),
                    ),
                  ),
                ),

                if (error != null) ...[
                  const SizedBox(height: AppSpacing.md - 4),
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),

                // Botón principal: usa elevatedButtonTheme (rosa, radio 15)
                SizedBox(
                  width: 169,
                  height: 39,
                  child: ElevatedButton(
                    onPressed: cargando ? null : _enviar,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                    ),
                    child: cargando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(textoPrincipal),
                  ),
                ),
                const SizedBox(height: 14),

                // Botón secundario: usa outlinedButtonTheme (morado, blanco)
                SizedBox(
                  width: 169,
                  height: 39,
                  child: OutlinedButton(
                    onPressed: cargando ? null : _cambiarModo,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(textoSecundario),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}