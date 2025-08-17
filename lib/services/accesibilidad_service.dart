import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AccesibilidadService with ChangeNotifier {
  // Configuración inicial
  bool _altoContraste = false;
  double _tamanoFuente = 1.0;
  bool _lecturaVoz = false;

  // Propiedades adicionales requeridas por tu aplicación
  bool _ttsEnabled = false;
  bool _highContrast = false;
  final FlutterTts _flutterTts = FlutterTts();

  // Constructor
  AccesibilidadService() {
    _initTts();
  }

  // Inicializar texto a voz
  Future<void> _initTts() async {
    await _flutterTts.setLanguage("es-ES");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  // Getters originales
  bool get altoContraste => _altoContraste;
  double get tamanoFuente => _tamanoFuente;
  bool get lecturaVoz => _lecturaVoz;

  // Getters adicionales requeridos por la aplicación
  bool get ttsEnabled => _ttsEnabled;
  bool get highContrast => _highContrast;

  // Métodos originales
  void toggleAltoContraste() {
    _altoContraste = !_altoContraste;
    notifyListeners();
  }

  void cambiarTamanoFuente(double tamano) {
    _tamanoFuente = tamano;
    notifyListeners();
  }

  void toggleLecturaVoz() {
    _lecturaVoz = !_lecturaVoz;
    notifyListeners();
  }

  // Métodos adicionales requeridos por la aplicación
  void toggleHighContrast() {
    _highContrast = !_highContrast;
    notifyListeners();
  }

  void toggleTts() {
    _ttsEnabled = !_ttsEnabled;
    notifyListeners();
  }

  Future<void> speak(String text) async {
    if (_ttsEnabled) {
      await _flutterTts.speak(text);
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }
}
