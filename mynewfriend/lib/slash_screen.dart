import 'package:flutter/material.dart';

import 'auth_repository.dart';
import 'core_theme.dart'; // AppColors, AppSpacing (ajusta la ruta si está en otra carpeta)
import 'home_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthRepository _auth = AuthRepository();

  @override
  void initState() {
    super.initState();
    _decidirDestino();
  }

  Future<void> _decidirDestino() async {
    final sesionFuture = _auth.cambiosDeSesion.first;
    await Future.delayed(const Duration(seconds: 4));
    final usuario = await sesionFuture;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            usuario != null ? const HomeScreen() : const OnboardingScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondoLila,
      body: SafeArea(
        child: Column(
          children: [
            // Logo, nombre, lema e indicador de carga, centrados
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'Imagenes/logo.png',
                      width: 210,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'ItiKaax',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primario,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Text(
                      'Adopta. Rescata. Ama.',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textosecundario,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const SizedBox(
                      width: 25,
                      height: 25,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: AppColors.primario,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Pie de pantalla
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(
                'Pachuca, Hidalgo',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textosecundario,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
