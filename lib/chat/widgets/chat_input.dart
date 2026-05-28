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
    required this.onDocumentCleared,
    required this.onDocumentSelected,
    this.selectedImage,
    this.selectedDocument,
    super.key,
  });

  final bool isLoading;
  final TextEditingController controller;
  final VoidCallback onSubmit;

  final DemoImage? selectedImage;
  final VoidCallback onImageCleared;
  final ValueChanged<DemoImage> onImageSelected;

  final DemoDocument? selectedDocument;
  final VoidCallback onDocumentCleared;
  final ValueChanged<DemoDocument> onDocumentSelected;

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
            if (selectedDocument != null)
              SelectedDocumentPreview(
                document: selectedDocument!,
                onClear: onDocumentCleared,
              ),
            Row(
              children: [
                ImagePickerButton(
                  enabled: !isLoading,
                  onSelected: onImageSelected,
                ),
                DocumentPickerButton(
                  enabled: !isLoading,
                  onSelected: onDocumentSelected,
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
    final colorScheme = context.colorScheme;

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
          Padding(
            padding: const EdgeInsets.all(2),
            child: IconButton(
              onPressed: onClear,
              iconSize: 16,
              style: IconButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(24, 24),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: colorScheme.surface,
              ),
              icon: const Icon(Icons.close),
            ),
          ),
        ],
      ),
    );
  }
}
