import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/accesibilidad_service.dart';

const Color colorAzul = Color(0xFF0F0E9F);

Widget buildAccesibilidadRow(BuildContext context) {
  return Consumer<AccesibilidadService>(
    builder: (context, acceService, child) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Botón para activar/desactivar texto a voz
          IconButton(
            icon: Icon(
              acceService.ttsEnabled ? Icons.volume_up : Icons.volume_off,
              color: colorAzul,
            ),
            onPressed: () {
              acceService.toggleTts();
              // Confirmación audible
              if (acceService.ttsEnabled) {
                acceService.speak("Texto a voz activado");
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Texto a voz desactivado')),
                );
              }
            },
            tooltip: 'Activar/desactivar texto a voz',
          ),

          // Botón para activar/desactivar alto contraste
          IconButton(
            icon: Icon(
              acceService.highContrast
                  ? Icons.contrast
                  : Icons.contrast_outlined,
              color: colorAzul,
            ),
            onPressed: () {
              acceService.toggleHighContrast();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    acceService.highContrast
                        ? 'Alto contraste activado'
                        : 'Alto contraste desactivado',
                  ),
                ),
              );
            },
            tooltip: 'Activar/desactivar alto contraste',
          ),
        ],
      );
    },
  );
}
