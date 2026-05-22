import 'dart:async';
import 'package:flutter/material.dart';
import '../models/message_model.dart';

class ChatProvider with ChangeNotifier {
  final List<MessageModel> _mockMessages = [];
  final StreamController<List<MessageModel>> _messageStreamController = StreamController<List<MessageModel>>.broadcast();

  Stream<List<MessageModel>> getMessageStream(String tripId) {
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!_messageStreamController.isClosed) {
        _messageStreamController.add(List.from(_mockMessages));
      }
    });
    return _messageStreamController.stream;
  }

  Future<void> sendMessage({
    required String tripId,
    required String senderId,
    required String receiverId,
    required String text,
    String? imageUrl,
    String? voiceUrl,
    int? voiceDuration,
  }) async {
    final message = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: receiverId,
      text: text,
      imageUrl: imageUrl,
      voiceUrl: voiceUrl,
      voiceDuration: voiceDuration,
      timestamp: DateTime.now(),
      isRead: false,
    );

    _mockMessages.add(message);
    notifyListeners();

    _handleAutoReply(tripId, text, receiverId, senderId);
  }

  void _handleAutoReply(String tripId, String incomingText, String responseSenderId, String responseReceiverId) {
    final cleanInput = incomingText.toLowerCase();
    String replyText = 'Ok, got it!';
    bool sendMockVoice = false;

    if (cleanInput.contains('hello') || cleanInput.contains('hi')) {
      replyText = 'Hello! I am on my way to your location now.';
    } else if (cleanInput.contains('where') || cleanInput.contains('far')) {
      replyText = 'Just navigating through Belcourt traffic, I should be there in about 3 minutes!';
    } else if (cleanInput.contains('ok') || cleanInput.contains('thanks') || cleanInput.contains('perfect')) {
      replyText = 'You are welcome! See you in a moment.';
    } else if (cleanInput.contains('voice') || cleanInput.contains('audio')) {
      sendMockVoice = true;
      replyText = 'Voice note received';
    }

    Future.delayed(const Duration(seconds: 3), () {
      final reply = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: responseSenderId,
        receiverId: responseReceiverId,
        text: replyText,
        voiceUrl: sendMockVoice ? 'simulated_incoming_audio' : null,
        voiceDuration: sendMockVoice ? 5 : null,
        timestamp: DateTime.now(),
        isRead: false,
      );
      _mockMessages.add(reply);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _messageStreamController.close();
    super.dispose();
  }
}