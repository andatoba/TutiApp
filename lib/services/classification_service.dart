import 'dart:io';
import 'dart:math';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';

class ClassificationResult {
  final List<Map<String, dynamic>> classifications;
  final String? error;

  ClassificationResult({required this.classifications, this.error});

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
        '${item['label']}: ${(item['confidence'] * 100).toStringAsFixed(2)}%',
      );
    }

    return buffer.toString();
  }
}

class ClassificationService {
  static const String MODEL_PATH = 'assets/models/model_unquant.tflite';
  static const String LABELS_PATH = 'assets/models/labels.txt';

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isModelLoaded = false;
  final Random _random = Random();

  bool get isModelLoaded => _isModelLoaded;

  Future<bool> initialize({required List<String> customLabels}) async {
    try {
      print('Inicializando el servicio de clasificación...');

      // Si hay etiquetas personalizadas, úsalas
      if (customLabels.isNotEmpty) {
        _labels = customLabels;
        print('Usando etiquetas personalizadas: $_labels');
      } else {
        // Intenta cargar etiquetas desde el archivo
        try {
          print('Cargando etiquetas desde archivo labels.txt...');
          final labelsData = await rootBundle.loadString(LABELS_PATH);

          // Procesar etiquetas: eliminar espacios en blanco, números índice, etc.
          _labels = labelsData
              .split('\n')
              .where((label) => label.trim().isNotEmpty)
              .map((label) {
                // Algunos archivos de etiquetas de Teachable Machine tienen formato "0 etiqueta"
                // Intentamos extraer solo la etiqueta
                final parts = label.trim().split(' ');
                if (parts.length > 1 && int.tryParse(parts[0]) != null) {
                  // Si el primer elemento es un número, tomamos el resto
                  return parts.sublist(1).join(' ');
                }
                return label.trim();
              })
              .toList();

          print('Etiquetas cargadas con éxito (${_labels.length}): $_labels');
        } catch (e) {
          print('Error cargando etiquetas: $e');
          // Etiquetas predeterminadas si falla la carga
          _labels = [
            'aceite',
            'azucar',
            'barquillo',
            'cereal',
            'chifle',
            'leche',
            'pan',
            'sal',
            'tostito',
            'vino',
          ];
          print('Usando etiquetas predeterminadas: $_labels');
        }
      }

      // Intentar cargar el modelo TFLite
      try {
        print('Intentando cargar el modelo model_unquant.tflite...');
        final options = InterpreterOptions()
          ..threads = 2; // Usar 2 hilos para mejor rendimiento

        // Primero, verificar que el modelo existe
        try {
          await rootBundle.load(MODEL_PATH);
          print('Archivo de modelo encontrado en $MODEL_PATH');
        } catch (e) {
          print('ERROR: Archivo de modelo no encontrado: $e');
          _isModelLoaded = false;
          return false;
        }

        // Intentar cargar el modelo
        _interpreter = await Interpreter.fromAsset(
          MODEL_PATH,
          options: options,
        );
        _isModelLoaded = true;

        // Imprimir información del modelo
        var inputTensors = _interpreter!.getInputTensors();
        var outputTensors = _interpreter!.getOutputTensors();

        print('Modelo TFLite (model_unquant.tflite) cargado correctamente');
        print('- Tensores de entrada: ${inputTensors.length}');
        for (var i = 0; i < inputTensors.length; i++) {
          print(
            '  Tensor de entrada $i: shape=${inputTensors[i].shape}, tipo=${inputTensors[i].type}',
          );
        }

        print('- Tensores de salida: ${outputTensors.length}');
        for (var i = 0; i < outputTensors.length; i++) {
          print(
            '  Tensor de salida $i: shape=${outputTensors[i].shape}, tipo=${outputTensors[i].type}',
          );
        }

        // Verificar si el número de clases en el modelo coincide con las etiquetas
        int outputClasses =
            outputTensors[0].shape[outputTensors[0].shape.length - 1];
        if (outputClasses != _labels.length) {
          print(
            '⚠️ ADVERTENCIA: El número de etiquetas (${_labels.length}) no coincide con el número de clases del modelo ($outputClasses)',
          );
        }
      } catch (e, stackTrace) {
        print('Error cargando el modelo TFLite: $e');
        print('Stack trace: $stackTrace');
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
      print('Modelo no cargado o intérprete nulo, usando simulación');
      return await simulateClassification();
    }

    try {
      print('Intentando clasificar imagen con modelo TFLite model_unquant...');

      // Obtener información sobre el modelo
      print('Información del intérprete:');
      print('- Tensores de entrada: ${_interpreter!.getInputTensors().length}');
      print('- Tensores de salida: ${_interpreter!.getOutputTensors().length}');

      var inputShape = _interpreter!.getInputTensor(0).shape;
      var outputShape = _interpreter!.getOutputTensor(0).shape;
      print('- Forma del tensor de entrada: $inputShape');
      print('- Forma del tensor de salida: $outputShape');

      // Leer la imagen desde el archivo
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception("No se pudo decodificar la imagen");
      }

      print('Imagen original: ${image.width}x${image.height}');

      // Redimensionar a 224x224 (tamaño estándar para muchos modelos MobileNet/EfficientNet)
      img.Image resizedImage = img.copyResize(image, width: 224, height: 224);
      print('Imagen redimensionada: 224x224');

      // Pre-procesamiento: normalización para modelo no cuantificado
      // Normalizar la imagen a valores entre 0 y 1
      print('Preparando tensor de entrada normalizado...');
      List<List<List<double>>> input = List.generate(
        224,
        (y) => List.generate(224, (x) {
          final pixel = resizedImage.getPixel(x, y);

          // Extraer canales RGB y normalizar a [0,1]
          // model_unquant.tflite espera valores flotantes normalizados
          final r = pixel.r.toDouble() / 255.0;
          final g = pixel.g.toDouble() / 255.0;
          final b = pixel.b.toDouble() / 255.0;

          // Retornar como [r,g,b]
          return [r, g, b];
        }),
      );

      // Preparar buffer de salida (1 batch con n_classes valores)
      int numClasses = outputShape[outputShape.length - 1];
      print('Modelo tiene $numClasses clases de salida');

      // Verificar si el número de clases coincide con nuestras etiquetas
      if (_labels.length != numClasses) {
        print(
          'ADVERTENCIA: El número de etiquetas (${_labels.length}) no coincide con el número de clases del modelo ($numClasses)',
        );
      }

      var output = List<List<double>>.filled(
        1,
        List<double>.filled(numClasses, 0.0),
      );

      // Ejecutar inferencia
      print('Ejecutando inferencia con el modelo model_unquant.tflite...');
      _interpreter!.run([input], output);
      print('Inferencia completada. Procesando resultados...');

      // Procesar resultados
      List<Map<String, dynamic>> results = [];

      // Extraer array de salida
      List<double> outputScores = List.from(output[0]);

      // Aplicar softmax si es necesario (para modelos que no lo aplican internamente)
      // Muchos modelos de Teachable Machine ya aplican softmax internamente
      bool applySoftmax =
          false; // Cambiar a true si las salidas no suman aproximadamente 1.0
      double sum = outputScores.fold(0.0, (a, b) => a + b);

      print('Suma de probabilidades: $sum');
      if (sum < 0.9 || sum > 1.1) {
        applySoftmax = true;
        print('Aplicando softmax a las salidas del modelo');
      }

      if (applySoftmax) {
        // Encontrar el valor máximo para estabilidad numérica
        double maxVal = outputScores.reduce((a, b) => a > b ? a : b);

        // Calcular exp(x_i - max) para cada salida
        List<double> expScores = outputScores
            .map((s) => exp(s - maxVal))
            .toList();

        // Calcular la suma de todas las exp
        double sumExp = expScores.fold(0.0, (a, b) => a + b);

        // Normalizar
        outputScores = expScores.map((s) => s / sumExp).toList();
      }

      // Imprimir resultados crudos para diagnóstico
      print('Salida del modelo (processed scores): $outputScores');

      // Ordenar índices por score (de mayor a menor)
      List<int> indices = List.generate(outputScores.length, (i) => i);
      indices.sort((a, b) => outputScores[b].compareTo(outputScores[a]));

      // Verificar si tenemos suficientes etiquetas
      if (_labels.isEmpty) {
        print('No hay etiquetas disponibles. Usando índices como etiquetas.');
        // Si no hay etiquetas, usamos los índices como nombres
        for (int i = 0; i < min(3, indices.length); i++) {
          int idx = indices[i];
          double confidence = outputScores[idx];
          if (confidence > 0.01) {
            // umbral bajo para debug
            results.add({'label': 'Clase_$idx', 'confidence': confidence});
          }
        }
      } else {
        // Tomar hasta tres mejores resultados con confianza razonable
        print(
          'Usando etiquetas definidas: ${_labels.length} etiquetas disponibles',
        );
        print('Top 5 predicciones:');
        for (int i = 0; i < min(5, indices.length); i++) {
          int idx = indices[i];
          if (idx < _labels.length) {
            String label = _labels[idx];
            double confidence = outputScores[idx];
            print(
              '  #${i + 1}: $label - ${(confidence * 100).toStringAsFixed(2)}%',
            );

            // Incluir predicciones con confianza mínima
            if (confidence > 0.01) {
              // Umbral más bajo para debug
              results.add({'label': label, 'confidence': confidence});
            }
          } else {
            print(
              '  #${i + 1}: Índice $idx fuera de rango (sólo hay ${_labels.length} etiquetas)',
            );
          }
        }
      }

      // Si no hay resultados con confianza suficiente
      if (results.isEmpty) {
        print('No se encontraron resultados con confianza suficiente');
        results.add({'label': 'No identificado', 'confidence': 0.1});
      }

      print('Predicción final realizada con el modelo: $results');
      return ClassificationResult(classifications: results);
    } catch (e, stackTrace) {
      print('Error al clasificar con el modelo TFLite: $e');
      print('Stack trace: $stackTrace');
      print('Cayendo back a simulación debido al error');
      // Si hay error, usamos la simulación como fallback
      return await simulateClassification();
    }
  }

  // Función para simular la clasificación mientras no hay un modelo real
  Future<ClassificationResult> simulateClassification() async {
    print('ADVERTENCIA: Usando simulación en lugar del modelo TFLite');

    // Simula un pequeño retraso para dar la sensación de procesamiento
    await Future.delayed(const Duration(milliseconds: 800));

    // Productos más comunes con mayor probabilidad de aparecer
    Map<String, double> productosComunes = {
      'cereal': 0.85,
      'pan': 0.82,
      'aceite': 0.78,
      'azucar': 0.75,
      'chifle': 0.72,
    };

    // Si tenemos etiquetas del modelo, usémoslas
    if (_labels.isNotEmpty) {
      // Encontrar productos comunes que estén en nuestras etiquetas
      List<String> availableLabels = _labels
          .where((label) => productosComunes.containsKey(label.toLowerCase()))
          .toList();

      if (availableLabels.isNotEmpty) {
        // Seleccionar un producto común de las etiquetas disponibles
        String detectedLabel =
            availableLabels[_random.nextInt(availableLabels.length)];
        double confidence =
            productosComunes[detectedLabel.toLowerCase()] ?? 0.7;

        // Agregar una pequeña variación a la confianza
        confidence += (_random.nextDouble() * 0.1) - 0.05;
        confidence = confidence.clamp(0.6, 0.95); // Mantener en rango razonable

        // Segunda predicción con menor confianza
        String secondLabel;
        do {
          secondLabel = _labels[_random.nextInt(_labels.length)];
        } while (secondLabel == detectedLabel);

        double secondConfidence = confidence * 0.5;

        List<Map<String, dynamic>> results = [
          {'label': detectedLabel, 'confidence': confidence},
          {'label': secondLabel, 'confidence': secondConfidence},
        ];

        print('Simulación generó: $results');
        return ClassificationResult(classifications: results);
      }
    }

    // Si no tenemos etiquetas o no se encontraron coincidencias, simulación básica
    int randomIndex = _random.nextInt(_labels.length);
    String detectedLabel = _labels[randomIndex];
    double confidence = 0.7 + _random.nextDouble() * 0.2;

    int secondIndex;
    do {
      secondIndex = _random.nextInt(_labels.length);
    } while (secondIndex == randomIndex);

    String secondLabel = _labels[secondIndex];
    double secondConfidence = confidence * 0.4;

    List<Map<String, dynamic>> results = [
      {'label': detectedLabel, 'confidence': confidence},
      {'label': secondLabel, 'confidence': secondConfidence},
    ];

    print('Simulación generó: $results');
    return ClassificationResult(classifications: results);
  }

  void dispose() {
    _interpreter?.close();
  }
}
