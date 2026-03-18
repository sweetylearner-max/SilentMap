import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/map_service.dart';
import '../theme/app_theme.dart';
import '../models/signal_point.dart';
import '../widgets/stat_strip.dart';
import '../widgets/zone_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  int _tab = 0;
  List<SignalPoint> _allPoints = [];

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    final svc = context.read<MapService>();
    final pts = await svc.loadAllPoints();
    setState(() => _allPoints = pts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Consumer<MapService>(
          builder: (_, svc, __) {
            final points = svc.isRecording
                ? svc.sessionPoints
                : _allPoints;

            return Column(
              children: [
                _buildTopBar(svc),
                _buildMap(svc, points),
                StatStrip(
                  kmWalked: svc.kmWalked,
                  points: svc.pointsRecorded,
                  deadZones: svc.deadZoneCount,
                  networkType: svc.networkType,
                ),
                _buildBottom(svc, points),
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────────────────
  Widget _buildTopBar(MapService svc) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: const BoxDecoration(
        color: AppTheme.bg,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          Row(
            children: [
              _PulseDot(color: svc.isRecording ? AppTheme.red : AppTheme.green),
              const SizedBox(width: 8),
              Text('silentmap',
                  style: GoogleFonts.dmMono(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary)),
            ],
          ),
          const Spacer(),
          if (svc.isRecording)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.redDim,
                border: Border.all(color: AppTheme.red.withOpacity(0.25)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  _PulseDot(color: AppTheme.red),
                  const SizedBox(width: 5),
                  Text('REC',
                      style: GoogleFonts.dmMono(
                          fontSize: 10, color: AppTheme.red)),
                ],
              ),
            ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _showMenu(context, svc),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border.all(color: AppTheme.border2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                  child: Text('⋯',
                      style: TextStyle(
                          fontSize: 16, color: AppTheme.textSecondary))),
            ),
          ),
        ],
      ),
    );
  }

  // ── Map ──────────────────────────────────────────────────
  Widget _buildMap(MapService svc, List<SignalPoint> points) {
    final center = svc.currentLocation ?? const LatLng(17.4499, 78.3800);

    return SizedBox(
      height: 300,
      child: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 15,
          backgroundColor: AppTheme.surface,
        ),
        children: [
          // OSM tile layer (offline-friendly, cached)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.silentmap',
            tileBuilder: _darkTileBuilder,
          ),

          // Route polyline
          if (points.length > 1)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: points.map((p) => p.location).toList(),
                  color: Colors.white.withOpacity(0.4),
                  strokeWidth: 2.5,
                  isDotted: true,
                ),
              ],
            ),

          // Heatmap dots
          CircleLayer(
            circles: points.map((p) {
              Color c;
              switch (p.level) {
                case SignalLevel.strong: c = AppTheme.green; break;
                case SignalLevel.average: c = AppTheme.yellow; break;
                case SignalLevel.weak:
                  c = AppTheme.yellow.withOpacity(0.6); break;
                case SignalLevel.dead: c = AppTheme.red; break;
              }
              return CircleMarker(
                point: p.location,
                radius: 12,
                color: c.withOpacity(0.35),
                borderColor: c.withOpacity(0.7),
                borderStrokeWidth: 1.5,
              );
            }).toList(),
          ),

          // Current location marker
          if (svc.currentLocation != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: svc.currentLocation!,
                  width: 20, height: 20,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                            color: AppTheme.blue.withOpacity(0.4),
                            blurRadius: 12)
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Dark tile builder — tints OSM tiles dark
  Widget _darkTileBuilder(
      BuildContext context, Widget tileWidget, TileImage tile) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        -0.7, 0, 0, 0, 255,
        0, -0.7, 0, 0, 255,
        0, 0, -0.7, 0, 255,
        0, 0, 0, 1, 0,
      ]),
      child: tileWidget,
    );
  }

  // ── Bottom panel ─────────────────────────────────────────
  Widget _buildBottom(MapService svc, List<SignalPoint> points) {
    return Expanded(
      child: Column(
        children: [
          // Tabs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _tab_('Zones', 0),
                const SizedBox(width: 4),
                _tab_('History', 1),
                const SizedBox(width: 4),
                _tab_('Stats', 2),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _tab == 0
                ? _zonesTab(points)
                : _tab == 1
                    ? _historyTab(points)
                    : _statsTab(svc),
          ),

          // Record button
          _buildRecBtn(svc),
        ],
      ),
    );
  }

  Widget _tab_(String label, int idx) {
    final active = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.surface2 : Colors.transparent,
          border: active ? Border.all(color: AppTheme.border2) : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: active
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary)),
      ),
    );
  }

  Widget _zonesTab(List<SignalPoint> points) {
    final bad = points
        .where((p) =>
            p.level == SignalLevel.dead || p.level == SignalLevel.weak)
        .toList();

    if (bad.isEmpty) {
      return Center(
        child: Text('No dead zones recorded yet',
            style: TextStyle(
                color: AppTheme.textDim, fontSize: 13)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: bad.length,
      itemBuilder: (_, i) => ZoneCard(point: bad[i]),
    );
  }

  Widget _historyTab(List<SignalPoint> points) {
    if (points.isEmpty) {
      return Center(
        child: Text('Start recording to see history',
            style: TextStyle(color: AppTheme.textDim, fontSize: 13)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: points.length,
      itemBuilder: (_, i) => ZoneCard(point: points[i]),
    );
  }

  Widget _statsTab(MapService svc) {
    final points = svc.sessionPoints.isNotEmpty
        ? svc.sessionPoints
        : _allPoints;

    int strong = 0, avg = 0, weak = 0, dead = 0;
    for (final p in points) {
      switch (p.level) {
        case SignalLevel.strong: strong++; break;
        case SignalLevel.average: avg++; break;
        case SignalLevel.weak: weak++; break;
        case SignalLevel.dead: dead++; break;
      }
    }
    final total = points.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _statBar('Strong signal', strong, total, AppTheme.green),
          _statBar('Average', avg, total, AppTheme.yellow),
          _statBar('Weak', weak, total, AppTheme.yellow.withOpacity(0.6)),
          _statBar('Dead zones', dead, total, AppTheme.red),
        ],
      ),
    );
  }

  Widget _statBar(String label, int count, int total, Color color) {
    final pct = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary)),
              Text('$count pts',
                  style: GoogleFonts.dmMono(
                      fontSize: 10, color: AppTheme.textDim)),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppTheme.surface2,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecBtn(MapService svc) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: svc.isRecording
                  ? null
                  : () async {
                      await svc.startRecording();
                      if (svc.currentLocation != null) {
                        _mapController.move(
                            svc.currentLocation!, 15);
                      }
                    },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: AppTheme.textPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (svc.isRecording) ...[
                      _PulseDot(color: AppTheme.red),
                      const SizedBox(width: 7),
                      Text('Recording...',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.bg)),
                    ] else ...[
                      Text('Start Recording',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.bg)),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: svc.isRecording
                ? () {
                    svc.stopRecording();
                    _loadPoints();
                  }
                : () async {
                    await svc.clearData();
                    _loadPoints();
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border.all(color: AppTheme.border2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                svc.isRecording ? 'Stop' : 'Clear',
                style: GoogleFonts.dmMono(
                    fontSize: 12, color: AppTheme.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMenu(BuildContext context, MapService svc) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _menuItem('📊 View all history', () {
              Navigator.pop(context);
              setState(() => _tab = 1);
            }),
            _menuItem('🗑️ Clear all data', () async {
              Navigator.pop(context);
              await svc.clearData();
              _loadPoints();
            }),
            _menuItem('ℹ️ About', () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(String label, VoidCallback onTap) {
    return ListTile(
      title: Text(label,
          style: const TextStyle(
              fontSize: 14, color: AppTheme.textPrimary)),
      onTap: onTap,
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: widget.color
              .withOpacity(0.4 + _ctrl.value * 0.6),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color:
                    widget.color.withOpacity(_ctrl.value * 0.5),
                blurRadius: 6)
          ],
        ),
      ),
    );
  }
}
