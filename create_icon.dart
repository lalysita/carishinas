import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

void main() async {
  // Crear el widget de la bandera
  final widget = Container(
    width: 192,
    height: 192,
    child: CustomPaint(
      painter: EcuadorFlagPainter(),
    ),
  );

  // Convertir a imagen
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  
  // Dibujar la bandera
  final paint = Paint();
  
  // Amarillo (mitad superior)
  paint.color = Color(0xFFFFDD00);
  canvas.drawRect(Rect.fromLTWH(0, 0, 192, 96), paint);
  
  // Azul (cuarto)
  paint.color = Color(0xFF0072CE);
  canvas.drawRect(Rect.fromLTWH(0, 96, 192, 48), paint);
  
  // Rojo (cuarto inferior)
  paint.color = Color(0xFFCE1126);
  canvas.drawRect(Rect.fromLTWH(0, 144, 192, 48), paint);
  
  final picture = recorder.endRecording();
  final img = await picture.toImage(192, 192);
  final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
  final pngBytes = byteData!.buffer.asUint8List();
  
  // Guardar el archivo
  final file = File('ecuador_flag_192.png');
  await file.writeAsBytes(pngBytes);
  print('Icono creado: ecuador_flag_192.png');
}

class EcuadorFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    
    // Amarillo (mitad superior)
    paint.color = Color(0xFFFFDD00);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height / 2), paint);
    
    // Azul (cuarto)
    paint.color = Color(0xFF0072CE);
    canvas.drawRect(Rect.fromLTWH(0, size.height / 2, size.width, size.height / 4), paint);
    
    // Rojo (cuarto inferior)
    paint.color = Color(0xFFCE1126);
    canvas.drawRect(Rect.fromLTWH(0, size.height * 3/4, size.width, size.height / 4), paint);
  }
  
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}