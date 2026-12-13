import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_core/tflite_core.dart';

class DiseasePrediction {
  final String disease;
  final double confidence;

  const DiseasePrediction({
    required this.disease,
    required this.confidence,
  });
}

class DiseaseClassifier {
  Interpreter? _interpreter;
  List<String> _labels = [];

  static const int imageSize = 128;

  Future<void> load() async {
    if (_interpreter != null) return;

    final labelsText = await rootBundle.loadString(
      'assets/ml/labels.txt',
    );
    _labels = labelsText
        .split('\n')
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList();

    if (_labels.length != 3) {
      throw StateError('Expected exactly 3 labels, found ${_labels.length}.');
    }

    _interpreter = await Interpreter.fromAsset(
      'assets/ml/plant_disease.tflite',
    );
  }

  Future<DiseasePrediction> predict(File imageFile) async {
    await load();

    final decodedImage = img.decodeImage(await imageFile.readAsBytes());
    if (decodedImage == null) {
      throw const FormatException('Could not read the selected image.');
    }

    final resized = img.copyResize(
      img.bakeOrientation(decodedImage),
      width: imageSize,
      height: imageSize,
    );

    // Input tensor: [1, 128, 128, 3], RGB float32 in 0-255.
    // The trained model includes its own Rescaling(1/255) layer.
    final input = [
      List.generate(
        imageSize,
        (y) => List.generate(imageSize, (x) {
          final pixel = resized.getPixel(x, y);
          return [
            pixel.r.toDouble(),
            pixel.g.toDouble(),
            pixel.b.toDouble(),
          ];
        }),
      ),
    ];

    final output = [List<double>.filled(_labels.length, 0.0)];
    _interpreter!.run(input, output);

    final scores = output.first;
    var bestIndex = 0;
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] > scores[bestIndex]) bestIndex = i;
    }

    return DiseasePrediction(
      disease: _labels[bestIndex],
      confidence: (scores[bestIndex].clamp(0.0, 1.0) * 100).toDouble(),
    );
  }

  void close() {
    _interpreter?.close();
    _interpreter = null;
  }
}
