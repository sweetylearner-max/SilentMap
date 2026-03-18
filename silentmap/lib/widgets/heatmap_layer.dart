import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/signal_point.dart';
import '../theme/app_theme.dart';

class HeatmapLayer extends StatelessWidget {
  final List<SignalPoint> points;
  final MapCamera camera;

  const HeatmapLayer({
    super.key,
    required this.points,
    required this.camera,
  });

  Color _colorFor(SignalLevel level) {
    switch (level) {
      case SignalLevel.strong: return AppTheme.green;
      case SignalLevel.average: return AppTheme.yellow;
      case SignalLevel.weak: return AppTheme.yellow.withOpacity(0.7);
      case SignalLevel.dead: return AppTheme.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HeatmapPainter(
          points: points, camera: camera, colorFor: _colorFor),
      size: Size.infinite,
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  final List<SignalPoint> points;
  final MapCamera camera;
  final Color Function(SignalLevel) colorFor;

  _HeatmapPainter(
      {required this.points,
      required this.camera,
      required this.colorFor});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in points) {
      final pt = camera.latLngToScreenPoint(p.location);
      final offset = Offset(pt.x.toDouble(), pt.y.toDouble());
      final color = colorFor(p.level);

      // Outer glow
      canvas.drawCircle(
        offset,
        28,
        Paint()
          ..color = color.withOpacity(0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );

      // Inner dot
      canvas.drawCircle(
        offset,
        7,
        Paint()..color = color.withOpacity(0.7),
      );

      // Center
      canvas.drawCircle(
        offset,
        3,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.points != points || old.camera != camera;
}

// Route polyline from signal points
List<LatLng> routeFromPoints(List<SignalPoint> points) =>
    points.map((p) => p.location).toList();
