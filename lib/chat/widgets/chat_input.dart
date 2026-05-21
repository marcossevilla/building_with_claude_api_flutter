import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/widgets.dart';
import 'package:flutter/material.dart';

class ChatInput extends StatelessWidget {
  const ChatInput({
    required this.isLoading,
    required this.controller,
    required this.onSubmit,
    required this.onImageCleared,
    required this.onImageSelected,
    this.selectedImage,
    super.key,
  });

  final bool isLoading;
  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onImageCleared;
  final ValueChanged<DemoImage> onImageSelected;
  final DemoImage? selectedImage;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selectedImage != null)
              SelectedImagePreview(
                image: selectedImage!,
                onClear: onImageCleared,
              ),
            Row(
              children: [
                ImagePickerButton(
                  enabled: !isLoading,
                  onSelected: onImageSelected,
                ),
                Expanded(
                  child: TextField(
                    maxLines: null,
                    controller: controller,
                    onSubmitted: isLoading ? null : (_) => onSubmit(),
                    textInputAction: TextInputAction.send,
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
          ],
        ),
      ),
    );
  }
}

class SelectedImagePreview extends StatelessWidget {
  @visibleForTesting
  const SelectedImagePreview({
    required this.image,
    required this.onClear,
    super.key,
  });

  final DemoImage image;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              image.assetPath,
              fit: BoxFit.cover,
              width: 80,
              height: 80,
            ),
          ),
          GestureDetector(
            onTap: onClear,
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: context.colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 16,
                color: context.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
