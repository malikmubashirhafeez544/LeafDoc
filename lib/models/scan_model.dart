import 'package:flutter/foundation.dart';

@immutable
class Scan {
  final String id;
  final String crop;
  final String disease;
  final int confidence;
  final DateTime date;
  final String note;
  final String advice;
  final String? imagePath;

  const Scan({
    required this.id,
    required this.crop,
    required this.disease,
    required this.confidence,
    required this.date,
    required this.note,
    required this.advice,
    this.imagePath,
  });

  String get title => '$crop - $disease';

  Scan copyWith({String? crop, String? note, String? imagePath}) => Scan(
        id: id,
        crop: crop ?? this.crop,
        disease: disease,
        confidence: confidence,
        date: date,
        note: note ?? this.note,
        advice: advice,
        imagePath: imagePath ?? this.imagePath,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'crop': crop,
        'disease': disease,
        'confidence': confidence,
        'created_at': date.toIso8601String(),
        'note': note,
        'advice': advice,
        'image_path': imagePath,
      };

  factory Scan.fromMap(Map<String, Object?> map) => Scan(
        id: map['id'] as String,
        crop: map['crop'] as String,
        disease: map['disease'] as String,
        confidence: (map['confidence'] as num).toInt(),
        date: DateTime.parse(map['created_at'] as String),
        note: (map['note'] as String?) ?? '',
        advice: (map['advice'] as String?) ?? '',
        imagePath: map['image_path'] as String?,
      );
}

@immutable
class DetectionResult {
  final String crop;
  final String disease;
  final int confidence;
  final String advice;
  final String? imagePath;

  const DetectionResult({
    required this.crop,
    required this.disease,
    required this.confidence,
    required this.advice,
    this.imagePath,
  });
}

@immutable
class PeriodStats {
  final int total;
  final Map<String, int> perDisease;

  const PeriodStats({required this.total, required this.perDisease});
}

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';
