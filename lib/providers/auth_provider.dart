import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? _userModel;
  bool _isLoading = false;
  bool _isDriver = false;

  UserModel? get userModel => _userModel;
  UserModel? get currentUser => _userModel; // Alias for safety across screens
  bool get isLoading => _isLoading;
  bool get isDriver => _isDriver;
  bool get isDriverMode => _isDriver; // Alias for safety

  AuthProvider() {
    _initializeUser();
  }

  void _initializeUser() {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        await fetchUserData(user.uid);
      } else {
        _setLocalMockUser();
      }
    });
  }

  void _setLocalMockUser() {
    _userModel = UserModel(
      uid: 'mock_user_123',
      name: 'Rider',
      email: 'rider@motogo.com',
      phone: '+213555000000',
      rating: 4.8,
      tripsCount: 12,
      isDriver: false,
      walletBalance: 2450.00,
      avatarUrl: '',
      yearsActive: 1,
    );
    notifyListeners();
  }

  Future<void> fetchUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        _userModel = UserModel.fromMap(doc.data() as Map<String, dynamic>);
        _isDriver = _userModel?.isDriver ?? false;
      } else {
        _setLocalMockUser();
      }
    } catch (e) {
      _setLocalMockUser();
    }
    notifyListeners();
  }

  Future<void> sendOTP(String phone) async {
    _isLoading = true;
    notifyListeners();
    // Simulate API delay for sending OTP
    await Future.delayed(const Duration(seconds: 1));
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> verifyOTP(String otp) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulate successful OTP validation and instantiate mock profile
    _userModel = UserModel(
      uid: 'mock_user_123',
      name: 'Rider',
      email: 'rider@motogo.com',
      phone: '+213555000000',
      rating: 4.8,
      tripsCount: 12,
      isDriver: _isDriver,
      walletBalance: 2450.00,
      avatarUrl: '',
      yearsActive: 1,
    );
    
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> selectRole(String role) async {
    _isLoading = true;
    notifyListeners();
    _isDriver = (role.toLowerCase() == 'driver');
    if (_userModel != null) {
      _userModel = _userModel!.copyWith(isDriver: _isDriver);
    }
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> loginWithPhone(String phone) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    
    _userModel = UserModel(
      uid: 'mock_user_123',
      name: 'Rider',
      email: 'rider@motogo.com',
      phone: phone,
      rating: 4.8,
      tripsCount: 12,
      isDriver: _isDriver,
      walletBalance: 2450.00,
      avatarUrl: '',
      yearsActive: 1,
    );
    
    _isLoading = false;
    notifyListeners();
    return true;
  }

  void toggleDriverMode(bool val) {
    _isDriver = val;
    if (_userModel != null) {
      _userModel = _userModel!.copyWith(isDriver: val);
    }
    notifyListeners();
  }

  Future<void> updateProfile({required String name, required String email, required String phone}) async {
    if (_userModel == null) return;
    _userModel = _userModel!.copyWith(name: name, email: email, phone: phone);
    notifyListeners();
  }

  Future<void> updateWalletBalance(double amount) async {
    if (_userModel == null) return;
    _userModel = _userModel!.copyWith(walletBalance: _userModel!.walletBalance + amount);
    notifyListeners();
  }

  Future<void> logout() async {
    _userModel = null;
    notifyListeners();
  }
}