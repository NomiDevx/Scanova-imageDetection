// lib/chats/chat_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:provider/provider.dart';
import 'package:image_dectection_app/chats/chat_text_field.dart';
import 'package:image_dectection_app/chats/message_bubble.dart';
import 'package:image_dectection_app/providers/history_provider.dart';
import 'package:image_dectection_app/models/detection_history.dart';

class ChatScreen extends StatefulWidget {
  final File? imageFile;
  final bool fromHistory;
  final String? historyImage;
  final List<Map<String, dynamic>>? fullChat;

  const ChatScreen({
    super.key,
    this.imageFile,
    this.fromHistory = false,
    this.historyImage,
    this.fullChat,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Track current chat for saving to history
  final List<Map<String, dynamic>> _currentChatMessages = [];
  bool _isNewChat = true;
  String? _currentImagePath;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // CASE 1: Load full chat from history
      if (widget.fromHistory && widget.fullChat != null) {
        _isNewChat = false;
        for (var msg in widget.fullChat!) {
          _insertMessage(msg, saveToHistory: false);
        }
        return;
      }

      // CASE 2: Show single historic message
      if (widget.fromHistory && widget.historyImage != null) {
        _isNewChat = false;
        final file = File(widget.historyImage!);
        final msg = {
          'text': 'Recent Search',
          'image': file,
          'isMe': true,
          'userId': 'historyUser',
        };
        _insertMessage(msg, saveToHistory: false);
        return;
      }

      // CASE 3: New image to analyze
      if (widget.imageFile != null) {
        _currentImagePath = widget.imageFile!.path;
        _addImageMessage(widget.imageFile!);
      }
    });
  }

  /// Centralized safe insertion helper
  void _insertMessage(Map<String, dynamic> msg, {bool saveToHistory = true}) {
    _messages.add(msg);

    if (saveToHistory) {
      _currentChatMessages.add(msg);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
      setState(() {});
    });
  }

  /// Add new image message and run ML Kit analysis
  void _addImageMessage(File imageFile) {
    final msg = {
      'text': '',
      'image': imageFile,
      'isMe': true,
      'userId': 'currentUser',
      'timestamp': DateTime.now(),
    };
    _insertMessage(msg);
    _analyzeImageWithMLKit(imageFile);
  }

  Future<void> _analyzeImageWithMLKit(File imgFile) async {
    final inputImage = InputImage.fromFile(imgFile);
    final options = ImageLabelerOptions(confidenceThreshold: 0.6);
    final labeler = ImageLabeler(options: options);

    List<ImageLabel> labels = [];
    try {
      labels = await labeler.processImage(inputImage);
    } catch (e) {
      labels = [];
    } finally {
      labeler.close();
    }

    if (!mounted) return;

    String detectedText;
    if (labels.isEmpty) {
      detectedText = "No labels detected in the image.";
    } else {
      detectedText = labels
          .map(
            (label) =>
                "${label.label} (${(label.confidence * 100).toStringAsFixed(1)}%)",
          )
          .join("\n");
      detectedText = "Detected Objects:\n$detectedText";
    }

    _addBotMessage(detectedText);

    // Save initial chat to history after analysis
    if (labels.isNotEmpty && _isNewChat) {
      _saveChatToHistory();
    }
  }

  void _addBotMessage(String text) {
    final msg = {
      'text': text,
      'image': null,
      'isMe': false,
      'userId': 'bot',
      'timestamp': DateTime.now(),
    };
    _insertMessage(msg);

    // Update history if this is an ongoing chat
    if (!_isNewChat && widget.fullChat != null) {
      _updateExistingChatHistory();
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final msg = {
      'text': text,
      'image': null,
      'isMe': true,
      'userId': 'currentUser',
      'timestamp': DateTime.now(),
    };

    _insertMessage(msg);
    _textController.clear();

    // Update history for existing chat
    if (!_isNewChat && widget.fullChat != null) {
      _updateExistingChatHistory();
    }

    // Simulate bot response
    Future.delayed(const Duration(milliseconds: 600), () {
      _addBotMessage(
        "Thanks for your message! I've analyzed your image and can provide more details if needed.",
      );
    });
  }

  /// Save new chat to history
  void _saveChatToHistory() {
    if (_currentChatMessages.isEmpty || _currentImagePath == null) return;

    try {
      print('=== SAVING CHAT TO HISTORY ===');
      print('Image path: $_currentImagePath');
      print('Messages count: ${_currentChatMessages.length}');

      // Debug: Print message structure
      for (var i = 0; i < _currentChatMessages.length; i++) {
        print('Message $i: ${_currentChatMessages[i]}');
      }

      final historyProvider = Provider.of<HistoryProvider>(
        context,
        listen: false,
      );
      final now = DateTime.now();

      // Prepare serializable messages
      List<Map<String, dynamic>> serializableMessages = [];

      for (var message in _currentChatMessages) {
        Map<String, dynamic> serializedMessage = {};

        message.forEach((key, value) {
          if (value == null) {
            serializedMessage[key] = null;
          } else if (value is String || value is num || value is bool) {
            serializedMessage[key] = value;
          } else if (value is File) {
            // Convert File to path string
            serializedMessage[key] = (value as File).path;
          } else if (value is List) {
            serializedMessage[key] = List.from(value);
          } else {
            // Convert any other object to string
            serializedMessage[key] = value.toString();
          }
        });

        serializableMessages.add(serializedMessage);
      }

      // Create history item
      final item = HistoryItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imagePath: _currentImagePath!,
        messages: serializableMessages,
        date: now.day.toString().padLeft(2, '0'),
        month: _getMonthName(now.month),
        time:
            "${now.hour % 12 == 0 ? 12 : now.hour % 12}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}",
        categoryId: 1,
      );

      print('Created HistoryItem:');
      print('  ID: ${item.id}');
      print('  Image Path: ${item.imagePath}');
      print('  Messages: ${item.messages.length}');
      print('  Date: ${item.date}');

      // Save to history
      historyProvider.addHistory(item);
      _isNewChat = false; // Mark as saved

      print('=== SAVE COMPLETE ===');
    } catch (e, stackTrace) {
      print('Error saving chat to history: $e');
      print('Stack trace: $stackTrace');
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  /// Update existing chat history with new messages
  void _updateExistingChatHistory() {
    try {
      final historyProvider = Provider.of<HistoryProvider>(
        context,
        listen: false,
      );

      // Find the current chat in history
      final currentChatIndex = historyProvider.history.indexWhere(
        (item) =>
            item.messages.isNotEmpty &&
            item.messages[0]['image'] != null &&
            (item.messages[0]['image'] is File
                ? (item.messages[0]['image'] as File).path == _currentImagePath
                : item.messages[0]['image'] == _currentImagePath),
      );

      if (currentChatIndex != -1) {
        // Update the existing chat with all current messages
        historyProvider.history[currentChatIndex].messages = List.from(
          _currentChatMessages,
        );
        historyProvider.saveToPreferences(); // Force save to SharedPreferences
      }
    } catch (e) {
      print('Error updating chat history: $e');
    }
  }

  Widget _buildItem(BuildContext context, int index) {
    if (index < 0 || index >= _messages.length) return const SizedBox();

    final message = _messages[index];
    return MessageBubble(
      message['text'] ?? '',
      message['userId'],
      message['isMe'],
      imagePath: message['image'] != null
          ? (message['image'] is File
                ? (message['image'] as File).path
                : message['image'])
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _buildItem(context, index),
            ),
          ),
          ChatTextField(
            controller: _textController,
            onSend: _sendMessage,
            onImageSelected: _addImageMessage,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
