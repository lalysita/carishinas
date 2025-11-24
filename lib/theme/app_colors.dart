import 'package:flutter/material.dart';

class AppColors {
  // Colores de la Bandera de Ecuador
  static const Color yellow = Color.fromARGB(
    255,
    237,
    213,
    59,
  ); // Amarillo de la bandera
  static const Color blue = Color(0xFF0072CE); // Azul de la bandera
  static const Color red = Color(0xFFCE1126); // Rojo de la bandera

  // Colores principales de la app
  static const Color primary = Color.fromARGB(255, 238, 217, 80);
  static const Color secondary = blue;
  static const Color accent = red;

  // Colores de fondo y superficie
  static const Color background = Color(0xFFFFFDF5);
  static const Color surface = Color(0xFFFFFFFF);

  // Colores de texto
  static const Color onSurface = Color(0xFF1E1E1E);
  static const Color onPrimary = Color(0xFF1E1E1E);
  static const Color onSecondary = Color(0xFFFFFFFF);
}
