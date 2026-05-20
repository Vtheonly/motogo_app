import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/message_model.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  
  Future<void> sendMessage(MessageModel message) async {
    await _firebaseService.sendMessage(message);
  }

  Stream<List<MessageModel>> getMessages(String orderId) {
    return _firebaseService.getMessages(orderId);
  }
}
