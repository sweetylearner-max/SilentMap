import 'package:flutter/foundation.dart';
import '../models/signal_point.dart';

import 'db_service_mobile.dart'
    if (dart.library.html) 'db_service_web.dart' as impl;

class DbService {
  static Future<void> insertPoint(SignalPoint p) =>
      impl.DbServiceImpl.insertPoint(p);

  static Future<List<SignalPoint>> getAllPoints() =>
      impl.DbServiceImpl.getAllPoints();

  static Future<List<SignalPoint>> getPointsInBounds(
          double minLat, double maxLat, double minLng, double maxLng) =>
      impl.DbServiceImpl.getPointsInBounds(minLat, maxLat, minLng, maxLng);

  static Future<void> clearAll() => impl.DbServiceImpl.clearAll();

  static Future<int> getCount() => impl.DbServiceImpl.getCount();
}
