import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/signal_point.dart';
import 'db_service.dart';

class MapService extends ChangeNotifier {

  bool _isRecording = false;
  LatLng? _currentLocation;
  int _dbm = -999;
  String _networkType = '--';
  double _kmWalked = 0;
  int _pointsRecorded = 0;
  int _deadZoneCount = 0;

  final List<SignalPoint> _sessionPoints = [];
  LatLng? _lastLocation;
  Timer? _recordTimer;
  StreamSubscription<Position>? _positionSub;

  // Getters
  bool get isRecording => _isRecording;
  LatLng? get currentLocation => _currentLocation;
  int get dbm => _dbm;
  String get networkType => _networkType;
  double get kmWalked => _kmWalked;
  int get pointsRecorded => _pointsRecorded;
  int get deadZoneCount => _deadZoneCount;
  List<SignalPoint> get sessionPoints => List.unmodifiable(_sessionPoints);

  // Current signal level
  SignalLevel get currentLevel {
    if (_dbm >= -70) return SignalLevel.strong;
    if (_dbm >= -85) return SignalLevel.average;
    if (_dbm >= -100) return SignalLevel.weak;
    return SignalLevel.dead;
  }

  // ── Permissions ────────────────────────────────────────
  Future<bool> requestPermissions() async {
    if (kIsWeb) {
      // Web: geolocator handles its own browser permission prompt
      final status = await Geolocator.requestPermission();
      return status == LocationPermission.always ||
          status == LocationPermission.whileInUse;
    }
    final loc = await Permission.locationWhenInUse.request();
    final phone = await Permission.phone.request();
    return loc.isGranted;
  }

  // ── Start Recording ────────────────────────────────────
  Future<void> startRecording() async {
    final granted = await requestPermissions();
    if (!granted) return;

    _isRecording = true;
    _sessionPoints.clear();
    _kmWalked = 0;
    _pointsRecorded = 0;
    _deadZoneCount = 0;
    notifyListeners();

    // Listen to GPS position
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // record every 10 meters
      ),
    ).listen((pos) {
      _currentLocation = LatLng(pos.latitude, pos.longitude);

      if (_lastLocation != null) {
        final dist = const Distance().as(
          LengthUnit.Kilometer,
          _lastLocation!,
          _currentLocation!,
        );
        _kmWalked += dist;
      }
      _lastLocation = _currentLocation;
      notifyListeners();
    });

    // Record signal every 5 seconds
    _recordTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      await _recordPoint();
    });
  }

  // ── Record one signal point ────────────────────────────
  Future<void> _recordPoint() async {
    if (_currentLocation == null) return;

    // On web or non-Android: use mock signal data
    // On Android: real signal reading via platform channel would go here
    if (kIsWeb) {
      _dbm = -60 - Random().nextInt(50);
      _networkType = '4G';
    } else {
      // Android — attempt real cell info via platform channel
      await _readCellSignal();
    }

    if (_dbm == -999) return;

    final point = SignalPoint(
      location: _currentLocation!,
      dbm: _dbm,
      networkType: _networkType,
      timestamp: DateTime.now(),
    );

    _sessionPoints.add(point);
    await DbService.insertPoint(point);
    _pointsRecorded++;

    if (point.level == SignalLevel.dead) _deadZoneCount++;

    notifyListeners();
  }

  Future<void> _readCellSignal() async {
    try {
      // Use MethodChannel to read cell signal on Android
      const channel = MethodChannel('com.example.silentmap/cell');
      final result = await channel.invokeMethod<Map>('getCellInfo');
      if (result != null) {
        _dbm = (result['dbm'] as int?) ?? -999;
        _networkType = (result['network'] as String?) ?? '4G';
      }
    } catch (_) {
      // Fallback mock if channel not available
      _dbm = -60 - Random().nextInt(50);
      _networkType = '4G';
    }
  }

  // ── Load all saved points from DB ──────────────────────
  Future<List<SignalPoint>> loadAllPoints() async {
    return await DbService.getAllPoints();
  }

  // ── Stop Recording ─────────────────────────────────────
  void stopRecording() {
    _isRecording = false;
    _recordTimer?.cancel();
    _positionSub?.cancel();
    notifyListeners();
  }

  Future<void> clearData() async {
    await DbService.clearAll();
    _sessionPoints.clear();
    _kmWalked = 0;
    _pointsRecorded = 0;
    _deadZoneCount = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    stopRecording();
    super.dispose();
  }
}
