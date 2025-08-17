import 'dart:io';
import 'dart:math';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:flutter/services.dart';

class ClassificationResult {
  final List<Map<String, dynamic>> classifications;
  final String? error;

  ClassificationResult({
    required this.classifications,
    this.error,
  });

  bool get hasError => error != null;

  @override
  String toString() {
    if (hasError) return error!;

    if (classifications.isEmpty) {
      return 'No se detectó ningún producto.';
    }

    StringBuffer buffer = StringBuffer();
    buffer.writeln('Resultado:');

    for (var item in classifications) {
      buffer.writeln(
          '${item['label']}: ${(item['confidence'] * 100).toStringAsFixed(2)}%');
    }

    return buffer.toString();
  }
}

class ClassificationService {
  static const String MODEL_PATH = 'assets/models/model.tflite';

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isModelLoaded = false;
  final Random _random = Random();

  bool get isModelLoaded => _isModelLoaded;

  Future<bool> initialize({required List<String> customLabels}) async {
    try {
      // Si hay etiquetas personalizadas, úsalas
      if (customLabels.isNotEmpty) {
        _labels = customLabels;
      } else {
        // Intenta cargar etiquetas desde el archivo
        try {
          final labelsData =
              await rootBundle.loadString('assets/models/labels.txt');
          _labels = labelsData
              .split('\n')
              .where((label) => label.trim().isNotEmpty)
              .toList();
        } catch (e) {
          print('Error cargando etiquetas: $e');
          // Etiquetas predeterminadas si falla la carga
          _labels = [
            'aceite',
            'azucar',
            'barquillo',
            'bocadillo de maiz',
            'cereal',
            'chifles',
            'leche',
            'pan',
            'sal',
            'vino'
          ];
        }
      }

      // Intentar cargar el modelo TFLite
      try {
        final options = InterpreterOptions();
        _interpreter = await Interpreter.fromAsset(
          'assets/models/model.tflite',
          options: options,
        );
        _isModelLoaded = true;
        print('Modelo TFLite cargado correctamente');
      } catch (e) {
        print('Error cargando el modelo TFLite: $e');
        _isModelLoaded = false;
      }

      return _isModelLoaded;
    } catch (e) {
      print('Error en inicialización del servicio: $e');
      return false;
    }
  }

  Future<ClassificationResult> classifyImage(File imageFile) async {
    if (!_isModelLoaded || _interpreter == null) {
      return await simulateClassification();
    }

    try {
      // Esta es una simplificación. En un caso real, necesitarías:
      // 1. Leer la imagen
      // 2. Preprocesarla (redimensionar, normalizar)
      // 3. Ejecutar la inferencia
      // 4. Interpretar los resultados

      // Como no tenemos un modelo real disponible, simulamos los resultados
      return await simulateClassification();
    } catch (e) {
      return ClassificationResult(
        classifications: [],
        error: 'Error al clasificar la imagen: $e',
      );
    }
  }

  // Función para simular la clasificación mientras no hay un modelo real
  Future<ClassificationResult> simulateClassification() async {
    // Simula un pequeño retraso para dar la sensación de procesamiento
    await Future.delayed(const Duration(milliseconds: 800));

    // Genera un índice aleatorio para las etiquetas
    int randomIndex = _random.nextInt(_labels.length);
    String detectedLabel = _labels[randomIndex];

    // Genera una confianza aleatoria entre 0.7 y 0.98
    double confidence = 0.7 + _random.nextDouble() * 0.28;

    // Genera otra clasificación con menor confianza
    int secondIndex = (randomIndex + 1) % _labels.length;
    String secondLabel = _labels[secondIndex];
    double secondConfidence = confidence * 0.4;

    List<Map<String, dynamic>> results = [
      {'label': detectedLabel, 'confidence': confidence},
      {'label': secondLabel, 'confidence': secondConfidence},
    ];

    return ClassificationResult(classifications: results);
  }

  void dispose() {
    _interpreter?.close();
  }
}
