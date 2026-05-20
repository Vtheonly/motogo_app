import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;
  
  bool get isLoading => _isLoading;

  Future<void> createOrder(OrderModel order) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firebaseService.createOrder(order);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Stream<List<OrderModel>> getCustomerOrders(String customerId) {
    return _firebaseService.getCustomerOrders(customerId);
  }

  Stream<List<OrderModel>> getDriverOrders(String driverId) {
    return _firebaseService.getDriverOrders(driverId);
  }
}
