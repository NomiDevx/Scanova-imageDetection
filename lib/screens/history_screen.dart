import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_dectection_app/models/detection_history.dart';
import 'package:image_dectection_app/screens/chat_screen.dart';
import 'package:provider/provider.dart';
import 'package:image_dectection_app/providers/history_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final historyProvider = Provider.of<HistoryProvider>(
      context,
      listen: false,
    );
    await historyProvider.loadHistory();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyProvider = Provider.of<HistoryProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection History'),
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (historyProvider.history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () =>
                  _showClearConfirmationDialog(context, historyProvider),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : historyProvider.history.isEmpty
          ? _buildEmptyState()
          : _buildHistoryList(historyProvider),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            "No detection history",
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            "Your detection results will appear here",
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(HistoryProvider historyProvider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Images: ${historyProvider.totalImages}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: historyProvider.history.length,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemBuilder: (context, index) {
              final item = historyProvider.history[index];
              return _buildHistoryItem(item, context, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(HistoryItem item, BuildContext context, int index) {
    // Find the first image message in the chat
    String? imagePath;
    String detectedText = "Image Analysis";

    for (var message in item.messages) {
      // Ensure imagePath is always a string path
      if (message['image'] != null) {
        if (message['image'] is File) {
          imagePath = (message['image'] as File).path;
        } else {
          imagePath = message['image']?.toString();
        }
      }

      // Get first non-me text for display
      if (message['isMe'] == false && message['text'] != null) {
        detectedText = message['text'].toString();
        // Take only the first line
        if (detectedText.contains('\n')) {
          detectedText = detectedText.split('\n').first;
        }
        break;
      }
    }

    // Extract confidence if available
    String confidence = "";
    if (detectedText.contains('(') && detectedText.contains('%)')) {
      final startIndex = detectedText.indexOf('(');
      final endIndex = detectedText.indexOf('%)') + 1;
      if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
        confidence = detectedText.substring(startIndex, endIndex);
        detectedText = detectedText.replaceAll(confidence, '').trim();
      }
    }

    // Limit text length for display
    if (detectedText.length > 30) {
      detectedText = '${detectedText.substring(0, 30)}...';
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[200],
            ),
            child: (imagePath != null && imagePath.isNotEmpty)
                ? Builder(
                    builder: (context) {
                      final file = File(imagePath!);
                      return file.existsSync()
                          ? Image.file(
                              file,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(
                                    Icons.photo,
                                    color: Colors.grey[400],
                                    size: 30,
                                  ),
                            )
                          : Icon(
                              Icons.photo,
                              color: Colors.grey[400],
                              size: 30,
                            );
                    },
                  )
                : Icon(Icons.photo, color: Colors.grey[400], size: 30),
          ),
        ),
        title: Text(
          detectedText.isEmpty ? "Image Analysis" : detectedText,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              "${item.date} ${item.month} • ${item.time}",
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            if (item.messages.length > 1)
              Text(
                "${item.messages.length} messages",
                style: TextStyle(color: Colors.blue[600], fontSize: 11),
              ),
          ],
        ),
        trailing: confidence.isNotEmpty
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green[100]!),
                ),
                child: Text(
                  confidence,
                  style: TextStyle(
                    color: Colors.green[800],
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              )
            : null,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ChatScreen(fromHistory: true, fullChat: item.messages),
            ),
          );
        },
        onLongPress: () {
          _showDeleteDialog(context, index);
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Item"),
        content: const Text("Are you sure you want to delete this item?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              _deleteItem(context, index);
              Navigator.of(context).pop();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deleteItem(BuildContext context, int index) async {
    final historyProvider = Provider.of<HistoryProvider>(
      context,
      listen: false,
    );

    try {
      await historyProvider.deleteHistory(index);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item deleted successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete item'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showClearConfirmationDialog(
    BuildContext context,
    HistoryProvider historyProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear History"),
        content: const Text(
          "Are you sure you want to clear all detection history?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await historyProvider.clearHistory();
              if (mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('History cleared successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
