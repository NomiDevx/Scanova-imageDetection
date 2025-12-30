import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:line_icons/line_icons.dart';

class ChatTextField extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final Function(File) onImageSelected;

  const ChatTextField({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onImageSelected,
  });

  @override
  State<ChatTextField> createState() => _ChatTextFieldState();
}

class _ChatTextFieldState extends State<ChatTextField> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _uploadFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
    );

    if (image != null) {
      Navigator.pop(context);
      widget.onImageSelected(File(image.path));
    }
  }

  Future<void> _openCamera() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1920,
    );

    if (photo != null) {
      Navigator.pop(context);
      widget.onImageSelected(File(photo.path));
    }
  }

  Widget _buildBottomSheetItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(
        text,
        style: TextStyle(color: Theme.of(context).primaryColor),
      ),
      onTap: onTap,
    );
  }

  void _showUploadBottomSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.secondary,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildBottomSheetItem(
                icon: LineIcons.upload,
                text: 'Upload from Device',
                onTap: _uploadFromGallery,
              ),
              const SizedBox(height: 16),
              _buildBottomSheetItem(
                icon: LineIcons.retroCamera,
                text: 'Open Camera',
                onTap: _openCamera,
              ),
              const SizedBox(height: 16),
              _buildBottomSheetItem(
                icon: LineIcons.link,
                text: 'Add from URL',
                onTap: () {
                  Navigator.pop(context);
                  print("Add from URL");
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            color: Colors.white,
            onPressed: _showUploadBottomSheet,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: widget.controller,
                decoration: const InputDecoration(
                  hintText: 'Type a query...',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.send, color: Theme.of(context).primaryColor),
              onPressed: widget.onSend,
            ),
          ),
        ],
      ),
    );
  }
}
