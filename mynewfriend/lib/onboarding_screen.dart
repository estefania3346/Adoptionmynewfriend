import 'package:flutter/material.dart';
 
import 'auth_screen.dart';
import 'core_theme.dart';
 
/// Pantalla de bienvenida (Etapa 1: una sola pantalla).
/// Basada en el frame "onboarding" del Figma.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
 
  void _continuar(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondoLila,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado: marca + Omitir
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'mynewFriend',
                    style: TextStyle(
                      color: AppColors.primario,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _continuar(context),
                    child: const Text(
                      'Omitir',
                      style: TextStyle(
                        color: Color(0xFF555555),
                        fontSize: 12,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
 
              // Ilustración (imagen local). Ocupa el espacio que sobre,
              // así se hace más chica en pantallas pequeñas y no se desborda.
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'Imagenes/onboarding.png',
                    width: double.infinity,
                    fit: BoxFit.contain, // Se ve la imagen completa, sin recortarla
                    errorBuilder: (context, error, stackTrace) => Container(
                      decoration: BoxDecoration(
                        color: AppColors.placeholderImagen,
                        border: Border.all(color: const Color(0xFFA8A8A8)),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.pets, size: 64, color: Color(0xFFA8A8A8)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
 
              // Textos
              const Text(
                'ADOPTA EN PACHUCA',
                style: TextStyle(
                  color: Color(0xFF777777),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Encuentra a tu compañero',
                style: TextStyle(
                  color: AppColors.textoprincipal,
                  fontSize: 25,
                  letterSpacing: -0.75,
                  height: 1.13,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Conoce perros y gatos rescatados que están listos para encontrar un hogar.',
                style: TextStyle(
                  color: Color(0xFF666666),
                  fontSize: 13,
                  height: 1.48,
                ),
              ),
 
              const SizedBox(height: 28),
 
              // Botón principal
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _continuar(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.etiqueta,
                    foregroundColor: AppColors.secundario,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Comenzar',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 9),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
