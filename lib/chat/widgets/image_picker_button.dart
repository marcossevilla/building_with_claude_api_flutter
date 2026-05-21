import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';
import 'package:flutter/material.dart';

class ImagePickerButton extends StatelessWidget {
  const ImagePickerButton({
    required this.onSelected,
    required this.enabled,
    super.key,
  });

  final bool enabled;
  final ValueChanged<DemoImage> onSelected;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Attach image',
      icon: const Icon(Icons.image_outlined),
      onPressed: enabled
          ? () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (_) => ImagePickerSheet(onSelected: onSelected),
            )
          : null,
    );
  }
}

class ImagePickerSheet extends StatelessWidget {
  @visibleForTesting
  const ImagePickerSheet({required this.onSelected, super.key});

  final ValueChanged<DemoImage> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select a demo image',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'A suggested prompt will be pre-filled — edit it or send as-is.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: DemoImage.values.length,
              itemBuilder: (context, index) {
                final image = DemoImage.values[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelected(image);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      image.assetPath,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
