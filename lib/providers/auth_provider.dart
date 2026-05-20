import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  User? _user;
  UserModel? _userModel;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _verificationId;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get verificationId => _verificationId;

  Future<void> initialize() async {
    _user = _firebaseService.currentUser;
    _isLoggedIn = _user != null;
    if (_isLoggedIn) {
      _userModel = await _firebaseService.getUser(_user!.uid);
    }
    notifyListeners();
  }

  Future<void> sendOTP(String phone) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firebaseService.verifyPhone(phone, (verificationId) {
        _verificationId = verificationId;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> verifyOTP(String smsCode) async {
    _isLoading = true;
    notifyListeners();
    try {
      final credential = await _firebaseService.verifyOTP(
        _verificationId!,
        smsCode,
      );
      _user = credential.user;
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> selectRole(String role) async {
    if (_user == null) return;
    final userModel = UserModel(
      uid: _user!.uid,
      phone: _user!.phoneNumber ?? '',
      role: role,
      createdAt: DateTime.now(),
    );
    await _firebaseService.saveUser(userModel);
    _userModel = userModel;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _firebaseService.signOut();
    _user = null;
    _userModel = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  bool get isCustomer => _userModel?.role == 'customer';
  bool get isDriver => _userModel?.role == 'driver';
  bool get isAdmin => _userModel?.role == 'admin';
}
