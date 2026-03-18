import 'package:latlong2/latlong.dart';

enum SignalLevel { strong, average, weak, dead }

class SignalPoint {
  final LatLng location;
  final int dbm; // signal strength in dBm
  final String networkType; // 4G, 5G, 3G, etc.
  final DateTime timestamp;

  const SignalPoint({
    required this.location,
    required this.dbm,
    required this.networkType,
    required this.timestamp,
  });

  SignalLevel get level {
    if (dbm >= -70) return SignalLevel.strong;
    if (dbm >= -85) return SignalLevel.average;
    if (dbm >= -100) return SignalLevel.weak;
    return SignalLevel.dead;
  }

  // 0.0 (dead) → 1.0 (strong)
  double get intensity {
    final clamped = dbm.clamp(-110, -50);
    return (clamped + 110) / 60.0;
  }

  String get levelLabel {
    switch (level) {
      case SignalLevel.strong: return 'Strong';
      case SignalLevel.average: return 'Average';
      case SignalLevel.weak: return 'Weak';
      case SignalLevel.dead: return 'Dead Zone';
    }
  }

  Map<String, dynamic> toMap() => {
        'lat': location.latitude,
        'lng': location.longitude,
        'dbm': dbm,
        'network': networkType,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };

  factory SignalPoint.fromMap(Map<String, dynamic> m) => SignalPoint(
        location: LatLng(m['lat'], m['lng']),
        dbm: m['dbm'],
        networkType: m['network'],
        timestamp:
            DateTime.fromMillisecondsSinceEpoch(m['timestamp']),
      );
}

class DeadZone {
  final LatLng center;
  final double radiusMeters;
  final String? nearbyAddress;
  final DateTime detectedAt;

  const DeadZone({
    required this.center,
    required this.radiusMeters,
    this.nearbyAddress,
    required this.detectedAt,
  });
}
