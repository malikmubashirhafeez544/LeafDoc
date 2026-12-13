import '../models/scan_model.dart';

// All data in this file is hard-coded sample data (Assignment 2 scope).
// Real storage (SQLite) and the TFLite model arrive in Assignment 3.

const String adviceEarlyBlight =
    'Remove affected leaves, avoid overhead watering and follow locally '
    'recommended disease-management guidance.';
const String adviceLateBlight =
    'Remove and destroy infected plants, improve air flow and avoid wet '
    'leaves. Ask a local expert about suitable fungicide.';
const String adviceHealthy =
    'No disease found. Keep watering at the base of the plant and check the '
    'leaves again in a week.';

final List<Scan> dummyScans = [
  Scan(
    id: 's1',
    crop: 'Tomato',
    disease: 'Early Blight',
    confidence: 96,
    date: DateTime(2026, 11, 28),
    note: 'Brown spots on lower leaves',
    advice: adviceEarlyBlight,
  ),
  Scan(
    id: 's2',
    crop: 'Potato',
    disease: 'Late Blight',
    confidence: 91,
    date: DateTime(2026, 11, 27),
    note: 'Dark patches near the stem, field A',
    advice: adviceLateBlight,
  ),
  Scan(
    id: 's3',
    crop: 'Pepper',
    disease: 'Healthy',
    confidence: 98,
    date: DateTime(2026, 11, 25),
    note: '',
    advice: adviceHealthy,
  ),
];

/// Results the fake classifier cycles through. The second one is below the
/// default 70% threshold so the "not sure" state can be demonstrated.
const List<DetectionResult> sampleResults = [
  DetectionResult(
    crop: 'Tomato',
    disease: 'Early Blight',
    confidence: 96,
    advice: adviceEarlyBlight,
  ),
  DetectionResult(
    crop: 'Tomato',
    disease: 'Early Blight',
    confidence: 45,
    advice: adviceEarlyBlight,
  ),
  DetectionResult(
    crop: 'Potato',
    disease: 'Late Blight',
    confidence: 91,
    advice: adviceLateBlight,
  ),
];

/// Sample statistics for the three period chips.
const Map<String, PeriodStats> sampleStats = {
  '7 Days': PeriodStats(
    total: 6,
    perDisease: {
      'Early Blight': 3,
      'Late Blight': 1,
      'Healthy': 1,
      'Other': 1,
    },
  ),
  '30 Days': PeriodStats(
    total: 15,
    perDisease: {
      'Early Blight': 6,
      'Late Blight': 4,
      'Healthy': 3,
      'Other': 2,
    },
  ),
  'All Time': PeriodStats(
    total: 24,
    perDisease: {
      'Early Blight': 10,
      'Late Blight': 6,
      'Healthy': 5,
      'Other': 3,
    },
  ),
};

const List<String> cropFilters = ['All', 'Tomato', 'Potato', 'Pepper'];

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

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
