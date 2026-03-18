import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/signal_point.dart';
import '../theme/app_theme.dart';

class ZoneCard extends StatelessWidget {
  final SignalPoint point;

  const ZoneCard({super.key, required this.point});

  Color get _color {
    switch (point.level) {
      case SignalLevel.strong: return AppTheme.green;
      case SignalLevel.average: return AppTheme.yellow;
      case SignalLevel.weak: return AppTheme.yellow;
      case SignalLevel.dead: return AppTheme.red;
    }
  }

  String get _badge {
    switch (point.level) {
      case SignalLevel.strong: return 'STRONG';
      case SignalLevel.average: return 'AVG';
      case SignalLevel.weak: return 'WEAK';
      case SignalLevel.dead: return 'DEAD';
    }
  }

  Color get _badgeBg {
    switch (point.level) {
      case SignalLevel.strong: return AppTheme.greenDim;
      case SignalLevel.average: return AppTheme.yellowDim;
      case SignalLevel.weak: return AppTheme.yellowDim;
      case SignalLevel.dead: return AppTheme.redDim;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: _color.withOpacity(0.5), blurRadius: 6)],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${point.location.latitude.toStringAsFixed(4)}, '
                  '${point.location.longitude.toStringAsFixed(4)}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  '${point.dbm} dBm · ${point.networkType} · '
                  '${_formatTime(point.timestamp)}',
                  style: GoogleFonts.dmMono(
                      fontSize: 10, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: _badgeBg,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(_badge,
                style: GoogleFonts.dmMono(fontSize: 9, color: _color)),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
