import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/trip_model.dart';

class TripProvider with ChangeNotifier {
  TripModel? _currentTrip;
  final List<TripModel> _tripHistory = [];

  TripModel? get currentTrip => _currentTrip;
  List<TripModel> get tripHistory => _tripHistory;

  TripProvider() {
    _loadMockHistory();
  }

  void _loadMockHistory() {
    _tripHistory.addAll([
      TripModel(
        id: 'trip_old_1',
        riderId: 'mock_user_123',
        driverName: 'Ahmed Benali',
        driverPhone: '+213550112233',
        pickupName: 'Port d\'Alger',
        pickupLatLng: const LatLng(36.7538, 3.0588),
        destinationName: 'Sidi M\'Hamed Market',
        destinationLatLng: const LatLng(36.7410, 3.0520),
        status: TripStatus.completed,
        price: 380.0,
        vehicleType: 'motorcycle',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        routePoints: [
          const LatLng(36.7538, 3.0588),
          const LatLng(36.7470, 3.0550),
          const LatLng(36.7410, 3.0520),
        ],
      ),
    ]);
  }

  // Used by driver mode to accept a dispatch job
  void acceptJobOffer(TripModel trip) {
    _currentTrip = trip.copyWith(status: TripStatus.accepted);
    notifyListeners();
  }

  void advanceTripStatus() {
    if (_currentTrip == null) return;

    if (_currentTrip!.status == TripStatus.accepted) {
      _currentTrip = _currentTrip!.copyWith(status: TripStatus.arriving);
    } else if (_currentTrip!.status == TripStatus.arriving) {
      _currentTrip = _currentTrip!.copyWith(status: TripStatus.pickedUp);
    } else if (_currentTrip!.status == TripStatus.pickedUp) {
      _currentTrip = _currentTrip!.copyWith(status: TripStatus.completed);
      _tripHistory.insert(0, _currentTrip!);
    }
    notifyListeners();
  }

  Future<void> requestTrip({
    required String pickupName,
    required LatLng pickupLatLng,
    required String destinationName,
    required LatLng destinationLatLng,
    required String vehicleType,
    required double price,
  }) async {
    _currentTrip = TripModel(
      id: 'trip_${DateTime.now().millisecondsSinceEpoch}',
      riderId: 'mock_user_123',
      pickupName: pickupName,
      pickupLatLng: pickupLatLng,
      destinationName: destinationName,
      destinationLatLng: destinationLatLng,
      status: TripStatus.searching,
      price: price,
      vehicleType: vehicleType,
      timestamp: DateTime.now(),
      routePoints: [
        pickupLatLng,
        LatLng((pickupLatLng.latitude + destinationLatLng.latitude) / 2, (pickupLatLng.longitude + destinationLatLng.longitude) / 2),
        destinationLatLng,
      ],
    );
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      _currentTrip = _currentTrip?.copyWith(
        status: TripStatus.accepted,
        driverId: 'driver_1',
        driverName: 'Ahmed Benali',
        driverPhone: '+213550112233',
      );
      notifyListeners();
    });
  }

  void cancelCurrentTrip() {
    if (_currentTrip != null) {
      _currentTrip = _currentTrip!.copyWith(status: TripStatus.cancelled);
      _tripHistory.insert(0, _currentTrip!);
    }
    _currentTrip = null;
    notifyListeners();
  }

  void clearActiveTrip() {
    _currentTrip = null;
    notifyListeners();
  }
}