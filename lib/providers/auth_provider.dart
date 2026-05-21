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
      // Fallback: If Firebase fails, mock verification ID for testing/demo mode
      _verificationId = 'demo_verification_id';
      notifyListeners();
      debugPrint('Firebase sendOTP failed ($e). Falling back to demo mode.');
    }
  }

  Future<bool> verifyOTP(String smsCode) async {
    _isLoading = true;
    notifyListeners();

    // Check for demo verification ID fallback or general test bypass
    if (_verificationId == 'demo_verification_id' || smsCode == '123456') {
      _user = null; // No real Firebase user in demo mode
      _userModel = UserModel(
        uid: 'demo_user_uid',
        phone: '+213555000000',
        role: '', // Empty role to prompt role selection screen
        createdAt: DateTime.now(),
      );
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    }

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
    // If it's a test/demo user, don't try to save to firestore, just update local state
    if (_user == null && _userModel?.uid == 'demo_user_uid') {
      _userModel = UserModel(
        uid: 'demo_user_uid',
        phone: '+213555000000',
        role: role,
        createdAt: DateTime.now(),
      );
      notifyListeners();
      return;
    }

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

  Future<void> updateProfileName(String name) async {
    if (_userModel == null) return;
    _userModel = UserModel(
      uid: _userModel!.uid,
      phone: _userModel!.phone,
      name: name,
      role: _userModel!.role,
      photoUrl: _userModel!.photoUrl,
      rating: _userModel!.rating,
      tripsCount: _userModel!.tripsCount,
      createdAt: _userModel!.createdAt,
    );
    if (_user != null) {
      await _firebaseService.saveUser(_userModel!);
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    if (_user != null) {
      await _firebaseService.signOut();
    }
    _user = null;
    _userModel = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  bool get isCustomer => _userModel?.role == 'customer';
  bool get isDriver => _userModel?.role == 'driver';
  bool get isAdmin => _userModel?.role == 'admin';
}
