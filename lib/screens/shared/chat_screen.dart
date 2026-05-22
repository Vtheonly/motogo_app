import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/message_model.dart';

class ChatScreen extends StatefulWidget {
  final String tripId;
  final String receiverId;
  final String receiverName;

  const ChatScreen({
    super.key,
    required this.tripId,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isRecording = false;
  int _recordDuration = 0;
  Timer? _recordTimer;

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    _recordTimer?.cancel();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startMockRecording() {
    setState(() {
      _isRecording = true;
      _recordDuration = 0;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordDuration++;
      });
    });
  }

  void _stopAndSendMockVoice() {
    _recordTimer?.cancel();
    setState(() {
      _isRecording = false;
    });

    final chatProv = Provider.of<ChatProvider>(context, listen: false);
    final myUid = Provider.of<AuthProvider>(context, listen: false).currentUser?.uid ?? 'me';

    chatProv.sendMessage(
      tripId: widget.tripId,
      senderId: myUid,
      receiverId: widget.receiverId,
      text: 'Voice note (0:$_recordDuration)',
      voiceUrl: 'simulated_local_audio_track',
      voiceDuration: _recordDuration,
    );
    _scrollToBottom();
  }

  void _sendTextMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    final chatProv = Provider.of<ChatProvider>(context, listen: false);
    final myUid = Provider.of<AuthProvider>(context, listen: false).currentUser?.uid ?? 'me';

    chatProv.sendMessage(
      tripId: widget.tripId,
      senderId: myUid,
      receiverId: widget.receiverId,
      text: text,
    );
    _msgController.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final chatProv = Provider.of<ChatProvider>(context);
    final myUid = Provider.of<AuthProvider>(context).currentUser?.uid ?? 'me';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.receiverName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Row(
              children: [
                Icon(Icons.circle, color: Color(0xFF19C37A), size: 8),
                SizedBox(width: 4),
                Text('Active Messenger', style: TextStyle(color: Color(0xFF19C37A), fontSize: 11)),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: chatProv.getMessageStream(widget.tripId),
              builder: (context, snapshot) {
                final messages = snapshot.data ?? [];
                _scrollToBottom();
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == myUid;
                    return _buildChatBubble(msg, isMe);
                  },
                );
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildChatBubble(MessageModel msg, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF6F6BFF) : Colors.grey[100],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.voiceUrl != null) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_circle_fill, color: isMe ? Colors.white : const Color(0xFF6F6BFF), size: 30),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 100,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isMe ? Colors.white54 : Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('Voice note (${msg.voiceDuration}s)', style: TextStyle(color: isMe ? Colors.white70 : Colors.black54, fontSize: 11)),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 4),
            ],
            Text(
              msg.text,
              style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[100]!)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(24),
                ),
                child: _isRecording
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Row(
                          children: [
                            const Icon(Icons.mic, color: Colors.red),
                            const SizedBox(width: 8),
                            Text(
                              'Recording Track... ${_recordDuration}s',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                            ),
                          ],
                        ),
                      )
                    : TextField(
                        controller: _msgController,
                        decoration: const InputDecoration(hintText: 'Type a message...', border: InputBorder.none),
                      ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onLongPress: _startMockRecording,
              onLongPressUp: _stopAndSendMockVoice,
              child: FloatingActionButton(
                mini: true,
                backgroundColor: const Color(0xFF6F6BFF),
                onPressed: _isRecording ? null : _sendTextMessage,
                child: Icon(_isRecording ? Icons.mic : Icons.send, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}