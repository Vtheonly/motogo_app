import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final String customerId;
  final String? driverId;
  final String status; // waiting, accepted, picked_up, in_progress, delivered, cancelled
  final double pickupLat;
  final double pickupLng;
  final double? dropoffLat;
  final double? dropoffLng;
  final String? pickupAddress;
  final String? dropoffAddress;
  final double price;
  final String? paymentMethod; // cash, card, wallet
  final DateTime? createdAt;
  final DateTime? acceptedAt;
  final DateTime? deliveredAt;
  final bool isDeleted;
  final String? customerName;
  final String? customerPhone;
  final String? driverName;
  final double? driverRating;

  OrderModel({
    required this.id,
    required this.customerId,
    this.driverId,
    required this.status,
    required this.pickupLat,
    required this.pickupLng,
    this.dropoffLat,
    this.dropoffLng,
    this.pickupAddress,
    this.dropoffAddress,
    this.price = 0.0,
    this.paymentMethod,
    this.createdAt,
    this.acceptedAt,
    this.deliveredAt,
    this.isDeleted = false,
    this.customerName,
    this.customerPhone,
    this.driverName,
    this.driverRating,
  });

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'driverId': driverId,
      'status': status,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropoffLat': dropoffLat,
      'dropoffLng': dropoffLng,
      'pickupAddress': pickupAddress ?? '',
      'dropoffAddress': dropoffAddress ?? '',
      'price': price,
      'paymentMethod': paymentMethod ?? 'cash',
      'createdAt': createdAt ?? DateTime.now(),
      'acceptedAt': acceptedAt,
      'deliveredAt': deliveredAt,
      'isDeleted': isDeleted,
      'customerName': customerName ?? '',
      'customerPhone': customerPhone ?? '',
      'driverName': driverName ?? '',
      'driverRating': driverRating ?? 0.0,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      customerId: map['customerId'] ?? '',
      driverId: map['driverId'],
      status: map['status'] ?? 'waiting',
      pickupLat: (map['pickupLat'] ?? 0.0).toDouble(),
      pickupLng: (map['pickupLng'] ?? 0.0).toDouble(),
      dropoffLat: (map['dropoffLat'] as num?)?.toDouble(),
      dropoffLng: (map['dropoffLng'] as num?)?.toDouble(),
      pickupAddress: map['pickupAddress'],
      dropoffAddress: map['dropoffAddress'],
      price: (map['price'] ?? 0.0).toDouble(),
      paymentMethod: map['paymentMethod'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      acceptedAt: (map['acceptedAt'] as Timestamp?)?.toDate(),
      deliveredAt: (map['deliveredAt'] as Timestamp?)?.toDate(),
      isDeleted: map['isDeleted'] ?? false,
      customerName: map['customerName'],
      customerPhone: map['customerPhone'],
      driverName: map['driverName'],
      driverRating: (map['driverRating'] as num?)?.toDouble(),
    );
  }
}
