import 'dart:io';
import 'package:flutter/material.dart';

class MessageBubble extends StatefulWidget {
  final String data;
  final bool isMe;
  final String userId;
  final String? imagePath;

  const MessageBubble(
    this.data,
    this.userId,
    this.isMe, {
    super.key,
    this.imagePath,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(widget.isMe ? 0.5 : -0.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    // Start animation after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Image message
    // if (widget.imagePath != null && widget.data.trim().isEmpty) {
    //   return SlideTransition(
    //     position: _slideAnimation,
    //     child: FadeTransition(
    //       opacity: _fadeAnimation,
    //       child: Container(
    //         margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
    //         alignment: widget.isMe
    //             ? Alignment.centerRight
    //             : Alignment.centerLeft,
    //         child: Container(
    //           decoration: BoxDecoration(
    //             borderRadius: BorderRadius.circular(16),
    //             boxShadow: [
    //               BoxShadow(
    //                 color: Colors.black.withOpacity(0.1),
    //                 blurRadius: 8,
    //                 offset: const Offset(0, 2),
    //               ),
    //             ],
    //           ),
    //           child: ClipRRect(
    //             borderRadius: BorderRadius.circular(16),
    //             child: Image.file(
    //               file,
    //               width: 140,
    //               height: 160,
    //               fit: BoxFit.cover,
    //             ),
    //           ),
    //         ),
    //       ),
    //     ),
    //   );
    // }
    if (widget.imagePath != null && widget.data.trim().isEmpty) {
  final file = File(widget.imagePath!);
  return SlideTransition(
    position: _slideAnimation,
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: file.existsSync()
              ? Image.file(
                  file,
                  width: 140,
                  height: 160,
                  fit: BoxFit.cover,
                )
              : Icon(Icons.photo, color: Colors.grey[400], size: 30),
        ),
      ),
    ),
  );
}


    // Text message
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Row(
          mainAxisAlignment: widget.isMe
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 280),
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: widget.isMe
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey[100],
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: widget.isMe
                        ? const Radius.circular(20)
                        : const Radius.circular(4),
                    bottomRight: widget.isMe
                        ? const Radius.circular(4)
                        : const Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  widget.data,
                  style: TextStyle(
                    color: widget.isMe ? Colors.white : Colors.black87,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
