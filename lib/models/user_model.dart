import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String phone;
  final String role; // customer, driver, admin
  final String? name;
  final String? photoUrl;
  final bool isBlocked;
  final DateTime? createdAt;
  final double? rating;
  final int? tripsCount;

  UserModel({
    required this.uid,
    required this.phone,
    required this.role,
    this.name,
    this.photoUrl,
    this.isBlocked = false,
    this.createdAt,
    this.rating,
    this.tripsCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phone': phone,
      'role': role,
      'name': name ?? '',
      'photoUrl': photoUrl ?? '',
      'isBlocked': isBlocked,
      'createdAt': createdAt ?? DateTime.now(),
      'rating': rating ?? 0.0,
      'tripsCount': tripsCount ?? 0,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      uid: id,
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'customer',
      name: map['name'],
      photoUrl: map['photoUrl'],
      isBlocked: map['isBlocked'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      rating: (map['rating'] ?? 0.0).toDouble(),
      tripsCount: map['tripsCount'] ?? 0,
    );
  }
}
