import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../models/driver_model.dart';

class MapProvider with ChangeNotifier {
  LatLng _currentLocation = const LatLng(36.7538, 3.0588); // Default: Port d'Alger
  bool _isLoadingLocation = true;
  final List<DriverModel> _nearbyDrivers = [];
  Timer? _simulationTimer;

  LatLng get currentLocation => _currentLocation;
  bool get isLoadingLocation => _isLoadingLocation;
  List<DriverModel> get nearbyDrivers => _nearbyDrivers;

  MapProvider() {
    _initMapSystem();
  }

  Future<void> _initMapSystem() async {
    _startDriverSimulation();
    await _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _currentLocation = LatLng(position.latitude, position.longitude);
    } catch (e) {
      // Keeps standard Algiers fallback coordinates safely
    }
    _isLoadingLocation = false;
    notifyListeners();
  }

  void _startDriverSimulation() {
    final random = Random();
    _nearbyDrivers.clear();
    _nearbyDrivers.addAll([
      DriverModel(
        id: 'driver_1',
        name: 'Ahmed Benali',
        phone: '+213550112233',
        position: const LatLng(36.7550, 3.0595),
        bearing: 45.0,
        vehicleType: 'motorcycle',
        vehiclePlate: '01294-116-16',
        rating: 4.9,
        isOnline: true,
      ),
      DriverModel(
        id: 'driver_2',
        name: 'Kamal Mansouri',
        phone: '+213550445566',
        position: const LatLng(36.7510, 3.0550),
        bearing: 180.0,
        vehicleType: 'cargo',
        vehiclePlate: '09384-319-16',
        rating: 4.7,
        isOnline: true,
      ),
      DriverModel(
        id: 'driver_3',
        name: 'Yacine Brahimi',
        phone: '+213550778899',
        position: const LatLng(36.7525, 3.0620),
        bearing: 270.0,
        vehicleType: 'motorcycle',
        vehiclePlate: '19483-118-16',
        rating: 4.8,
        isOnline: true,
      ),
    ]);

    _simulationTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      for (int i = 0; i < _nearbyDrivers.length; i++) {
        final d = _nearbyDrivers[i];
        double latOffset = (random.nextDouble() - 0.5) * 0.0004;
        double lngOffset = (random.nextDouble() - 0.5) * 0.0004;
        _nearbyDrivers[i] = d.copyWith(
          position: LatLng(d.position.latitude + latOffset, d.position.longitude + lngOffset),
          bearing: random.nextDouble() * 360,
        );
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}