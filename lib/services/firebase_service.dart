import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../models/message_model.dart';

class FirebaseService {
  // Lazy getters — only accessed when a method is actually called,
  // not at construction time. Prevents crash if Firebase isn't initialized.
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  // ==================== AUTH ====================
  User? get currentUser => _auth.currentUser;

  Future<void> verifyPhone(String phone, Function(String) onCodeSent) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (error) {
        throw Exception(error.message);
      },
      codeSent: (verificationId, forceResendingToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {},
    );
  }

  Future<UserCredential> verifyOTP(
      String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async => await _auth.signOut();

  // ==================== USERS ====================
  Future<void> saveUser(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map(
      (doc) => doc.exists ? UserModel.fromMap(doc.data()!, doc.id) : null,
    );
  }

  // ==================== ORDERS ====================
  Future<String> createOrder(OrderModel order) async {
    final doc = await _firestore.collection('orders').add(order.toMap());
    return doc.id;
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    await _firestore.collection('orders').doc(orderId).update(data);
  }

  Stream<List<OrderModel>> getOrdersByStatus(String status) {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: status)
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<OrderModel>> getCustomerOrders(String customerId) {
    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<OrderModel>> getDriverOrders(String driverId) {
    return _firestore
        .collection('orders')
        .where('driverId', isEqualTo: driverId)
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<OrderModel?> getOrderStream(String orderId) {
    return _firestore.collection('orders').doc(orderId).snapshots().map(
      (doc) => doc.exists ? OrderModel.fromMap(doc.data()!, doc.id) : null,
    );
  }

  // ==================== CHAT ====================
  Future<void> sendMessage(MessageModel message) async {
    await _firestore
        .collection('orders')
        .doc(message.orderId)
        .collection('messages')
        .add(message.toMap());
  }

  Stream<List<MessageModel>> getMessages(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .collection('messages')
        .where('isDeleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // ==================== STORAGE ====================
  Future<String> uploadImage(File file, String path) async {
    final ref = _storage.ref().child(path);
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<String> uploadVoice(File file, String path) async {
    final ref = _storage.ref().child(path);
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  // ==================== NOTIFICATIONS ====================
  Future<String?> getFCMToken() async {
    await _messaging.requestPermission();
    return await _messaging.getToken();
  }

  Future<void> saveFCMToken(String uid) async {
    final token = await getFCMToken();
    if (token != null) {
      await _firestore.collection('users').doc(uid).update({'fcmToken': token});
    }
  }

  // ==================== LOCATION ====================
  Future<void> updateDriverLocation(
      String driverId, double lat, double lng) async {
    await _firestore.collection('drivers').doc(driverId).set({
      'lat': lat,
      'lng': lng,
      'updatedAt': DateTime.now(),
    });
  }

  Stream<Map<String, dynamic>?> getDriverLocation(String driverId) {
    return _firestore.collection('drivers').doc(driverId).snapshots().map(
      (doc) => doc.exists ? doc.data()! : null,
    );
  }
}
