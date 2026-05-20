import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/firebase_service.dart';

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final FirebaseService _firebaseService = FirebaseService();
  Position? _currentPosition;
  
  Position? get currentPosition => _currentPosition;

  Future<void> updateCurrentLocation() async {
    _currentPosition = await _locationService.getCurrentLocation();
    notifyListeners();
  }

  Future<void> updateDriverLocation(String driverId, double lat, double lng) async {
    await _firebaseService.updateDriverLocation(driverId, lat, lng);
  }
}
