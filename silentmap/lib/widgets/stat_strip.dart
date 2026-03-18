import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class StatStrip extends StatelessWidget {
  final double kmWalked;
  final int points;
  final int deadZones;
  final String networkType;

  const StatStrip({
    super.key,
    required this.kmWalked,
    required this.points,
    required this.deadZones,
    required this.networkType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bg,
        border: Border(
          top: BorderSide(color: AppTheme.border),
          bottom: BorderSide(color: AppTheme.border),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _stat('${kmWalked.toStringAsFixed(1)}', 'km walked',
              AppTheme.green),
          _divider(),
          _stat('$points', 'data pts', AppTheme.blue),
          _divider(),
          _stat('$deadZones', 'dead zones', AppTheme.red),
          _divider(),
          _stat(networkType == '--' ? '--' : networkType,
              'network', AppTheme.yellow),
        ],
      ),
    );
  }

  Widget _stat(String val, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(val,
              style: GoogleFonts.dmMono(
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                  color: color,
                  height: 1)),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                  fontSize: 9, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1, height: 28,
        color: AppTheme.border2,
        margin: const EdgeInsets.symmetric(horizontal: 4),
      );
}
