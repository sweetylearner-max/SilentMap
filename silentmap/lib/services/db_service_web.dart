import '../models/signal_point.dart';

// Web: in-memory storage (no sqflite on web)
class DbServiceImpl {
  static final List<SignalPoint> _store = [];

  static Future<void> insertPoint(SignalPoint p) async {
    _store.add(p);
  }

  static Future<List<SignalPoint>> getAllPoints() async {
    return List.from(_store.reversed);
  }

  static Future<List<SignalPoint>> getPointsInBounds(
      double minLat, double maxLat, double minLng, double maxLng) async {
    return _store.where((p) =>
        p.location.latitude >= minLat &&
        p.location.latitude <= maxLat &&
        p.location.longitude >= minLng &&
        p.location.longitude <= maxLng).toList();
  }

  static Future<void> clearAll() async {
    _store.clear();
  }

  static Future<int> getCount() async => _store.length;
}
