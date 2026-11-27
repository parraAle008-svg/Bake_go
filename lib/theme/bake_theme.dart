import 'package:flutter/material.dart';

class BakeColors {
  static const Color espresso = Color(0xFF2A1508);
  static const Color barraLateral = Color(0xFF3D2110); // Tono distinto al de Favoritos
  static const Color espressoOscuro = Color(0xFF1D0E05);
  static const Color caramelo = Color(0xFF9E5A28);
  static const Color trigoDorado = Color(0xFFE5A910);
  static const Color cremaFondo = Color(0xFFF9F4EC);
  static const Color cremaTarjeta = Color(0xFFFFFCF7);
  static const Color arenaSuave = Color(0xFFEDE3D2);
  static const Color textoOscuro = Color(0xFF241207);
  static const Color textoSecundario = Color(0xFF6E5849);
  static const Color exito = Color(0xFF2E7D32);
  static const Color alerta = Color(0xFFC62828);
}

ThemeData buildBakeTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: BakeColors.cremaFondo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: BakeColors.caramelo,
      primary: BakeColors.caramelo,
      secondary: BakeColors.trigoDorado,
      surface: BakeColors.cremaTarjeta,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: BakeColors.espresso,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}