import 'package:flutter/foundation.dart';

import '../models/scan_model.dart';
import 'app_database.dart';
import 'dummy_scans.dart';

/// ChangeNotifier state backed by SQLite in the real application.
class ScanStore extends ChangeNotifier {
  ScanStore._();
  static final ScanStore instance = ScanStore._();

  final List<Scan> _scans = [];
  int _threshold = 70;
  bool _databaseReady = false;
  bool _initializing = false;

  List<Scan> get scans => List.unmodifiable(_scans);
  int get threshold => _threshold;
  bool get isDatabaseReady => _databaseReady;

  /// Called by main() before displaying the app.
  /// A new installation starts with an empty history.
  Future<void> initialize() async {
    if (_databaseReady || _initializing) return;

    _initializing = true;
    try {
      final saved = await AppDatabase.instance.getAllScans();
      _scans
        ..clear()
        ..addAll(saved);
      _databaseReady = true;
      notifyListeners();
    } finally {
      _initializing = false;
    }
  }

  Scan? byId(String id) {
    for (final scan in _scans) {
      if (scan.id == id) return scan;
    }
    return null;
  }

  Future<void> add(Scan scan) async {
    if (_databaseReady) {
      await AppDatabase.instance.insertScan(scan);
    }
    _scans.removeWhere((item) => item.id == scan.id);
    _scans.insert(0, scan);
    notifyListeners();
  }

  Future<void> update(Scan scan) async {
    final index = _scans.indexWhere((item) => item.id == scan.id);
    if (index < 0) return;

    if (_databaseReady) {
      await AppDatabase.instance.updateScan(scan);
    }
    _scans[index] = scan;
    notifyListeners();
  }

  Future<void> remove(String id) async {
    if (_databaseReady) {
      await AppDatabase.instance.deleteScan(id);
    }
    _scans.removeWhere((scan) => scan.id == id);
    notifyListeners();
  }

  Future<void> clear() async {
    if (_databaseReady) {
      await AppDatabase.instance.deleteAllScans();
    }
    _scans.clear();
    notifyListeners();
  }

  void setThreshold(int value) {
    _threshold = value.clamp(0, 100).toInt();
    notifyListeners();
  }

  /// Sample records are loaded only by the widget-test setup.
  /// Production main() calls initialize(), never reset().
  void reset() {
    _scans
      ..clear()
      ..addAll(dummyScans);
    _threshold = 70;
    _databaseReady = false;
    _initializing = false;
    notifyListeners();
  }
}
