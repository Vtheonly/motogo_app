import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String orderId;
  final String type; // text, image, voice
  final String? text;
  final String? imageUrl;
  final String? voiceUrl;
  final String senderId;
  final String? senderName;
  final DateTime? createdAt;
  final bool isDeleted;

  MessageModel({
    required this.id,
    required this.orderId,
    required this.type,
    this.text,
    this.imageUrl,
    this.voiceUrl,
    required this.senderId,
    this.senderName,
    this.createdAt,
    this.isDeleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'type': type,
      'text': text ?? '',
      'imageUrl': imageUrl ?? '',
      'voiceUrl': voiceUrl ?? '',
      'senderId': senderId,
      'senderName': senderName ?? '',
      'createdAt': createdAt ?? DateTime.now(),
      'isDeleted': isDeleted,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    return MessageModel(
      id: id,
      orderId: map['orderId'] ?? '',
      type: map['type'] ?? 'text',
      text: map['text'],
      imageUrl: map['imageUrl'],
      voiceUrl: map['voiceUrl'],
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      isDeleted: map['isDeleted'] ?? false,
    );
  }
}
