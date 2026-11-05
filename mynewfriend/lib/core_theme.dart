import 'package:flutter/material.dart';
 
/// Paleta de ItiKaax tomada del Figma (frame "paletadecolores" y pantallas).
class AppColors {
  // Bases (títulos, subtítulos, marca)
  static const Color primario = Color(0xFFE42C64); // Rosa ItiKaax: logo, botón principal, ícono activo
  static const Color secundario = Color(0xFF321BA4); // Morado: botón "Registrarme", bordes
  static const Color complemento = Color(0xFF121B74); // Estilo "Complemento" del Figma
 
  // Fondos
  static const Color fondo = Color(0xFFF9F9F9); // Fondo de catálogo (blanco/hueso)
  static const Color fondoLila = Color(0xFFD4D0EA); // Fondo de inicio de sesión / onboarding
  static const Color header = Color(0x30321BA4); // Morado al 19 % (header del catálogo)
  static const Color tarjeta = Colors.white;
  static const Color placeholderImagen = Color(0xFFD6D6D6);
 
  // Textos
  static const Color textoprincipal = Color(0xFF161616);
  static const Color textosecundario = Color(0xFF6B6B6B);
  static const Color textoHint = Color(0xFF888888);
 
  // Estados / notificaciones
  static const Color exito = Color(0xFF4CAF50);
  static const Color error = Color(0xFFFF3D00);
  static const Color deshabilitado = Color(0xFFD9D9D9); // Estilo "Disabled" (nav inactiva)
 
  // Etiquetas de mascotas
  static const Color etiqueta = Color(0xFFB6EAE8); // Chip seleccionado ("Todos")
  static const Color acento = Color(0xFFFFC107);
 
  // Extras de la paleta
  static const Color azul = Color(0xFF1877F2);
  static const Color lavanda = Color(0xFFECEAF4);
  static const Color grisAzulado = Color(0xFF7C7FA1);
 
  // Bordes
  static const Color borde = Color(0xFFBCBCBC);
  static const Color bordeInput = Color(0xFF3D5698);
 
  // Nombres anteriores, para que no fallen otros archivos que ya los usan
  static const Color boton = primario;
  static const Color primarioclaro = fondoLila;
}
 
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}
 
/// Radios usados en el Figma.
class AppRadius {
  static const double tarjeta = 10.0; // Cards de mascotas
  static const double boton = 15.0; // Iniciar sesión / Registrarme
  static const double input = 20.0; // Campos de correo y contraseña
  static const double chip = 30.0; // Filtros Todos / Perros / Gatos
}
 
// Se deja el nombre original para que main.dart siga funcionando sin cambios.
ThemeData buildmynewfriendTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.fondo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primario,
      primary: AppColors.primario,
      onPrimary: Colors.white,
      secondary: AppColors.secundario,
      onSecondary: Colors.white,
      tertiary: AppColors.etiqueta,
      error: AppColors.error,
      surface: AppColors.fondo,
      onSurface: AppColors.textoprincipal,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.header,
      foregroundColor: AppColors.primario,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.primario,
        letterSpacing: -0.4,
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.textoprincipal,
      ),
      titleMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppColors.textoprincipal,
      ),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.textosecundario),
      bodySmall: TextStyle(fontSize: 12, color: AppColors.textoHint),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.boton),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.secundario,
        side: const BorderSide(color: AppColors.secundario, width: 2),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.boton),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Color(0xFFCBCACA), fontSize: 16),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.bordeInput),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.secundario, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFF4F4F4),
      selectedColor: AppColors.etiqueta,
      labelStyle: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        color: Color(0xFF505050),
      ),
      side: const BorderSide(color: Color(0xFFAAAAAA), width: 0.8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFFF8F8F8),
      selectedItemColor: AppColors.primario,
      unselectedItemColor: AppColors.deshabilitado,
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      unselectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dividerColor: const Color(0xFFE1E1E1),
  );
}

