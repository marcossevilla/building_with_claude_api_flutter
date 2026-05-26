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
    required this.onPdfCleared,
    required this.onPdfSelected,
    this.selectedImage,
    this.selectedPdf,
    super.key,
  });

  final bool isLoading;
  final TextEditingController controller;
  final VoidCallback onSubmit;

  final DemoImage? selectedImage;
  final VoidCallback onImageCleared;
  final ValueChanged<DemoImage> onImageSelected;

  final DemoPdf? selectedPdf;
  final VoidCallback onPdfCleared;
  final ValueChanged<DemoPdf> onPdfSelected;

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
            if (selectedPdf != null)
              SelectedPdfPreview(pdf: selectedPdf!, onClear: onPdfCleared),
            Row(
              children: [
                ImagePickerButton(
                  enabled: !isLoading,
                  onSelected: onImageSelected,
                ),
                PdfPickerButton(
                  enabled: !isLoading,
                  onSelected: onPdfSelected,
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
          GestureDetector(
            onTap: onClear,
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 16,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SelectedPdfPreview extends StatelessWidget {
  @visibleForTesting
  const SelectedPdfPreview({
    required this.pdf,
    required this.onClear,
    super.key,
  });

  final DemoPdf pdf;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.picture_as_pdf_outlined,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  pdf.displayName,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onClear,
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 16,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
