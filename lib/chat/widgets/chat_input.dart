import 'package:flutter/material.dart';

class ChatInput extends StatelessWidget {
  const ChatInput({
    required this.controller,
    required this.isLoading,
    required this.onSubmit,
    super.key,
  });

  final bool isLoading;
  final VoidCallback onSubmit;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                maxLines: null,
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: isLoading ? null : (_) => onSubmit(),
                decoration: const InputDecoration(
                  hintText: 'Message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: isLoading ? null : onSubmit,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
