import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';
import 'package:flutter/material.dart';

IconData _iconFor(DocumentType type) => switch (type) {
  DocumentType.csv => Icons.table_chart_outlined,
  DocumentType.pdf => Icons.picture_as_pdf_outlined,
};

class DocumentPickerButton extends StatelessWidget {
  const DocumentPickerButton({
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  final bool enabled;
  final ValueChanged<DemoDocument> onSelected;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Attach document',
      icon: const Icon(Icons.attach_file),
      onPressed: enabled
          ? () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (_) => DocumentPickerSheet(onSelected: onSelected),
            )
          : null,
    );
  }
}

class DocumentPickerSheet extends StatelessWidget {
  @visibleForTesting
  const DocumentPickerSheet({required this.onSelected, super.key});

  final ValueChanged<DemoDocument> onSelected;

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
              'Select a demo document',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'A suggested prompt will be pre-filled — edit it or send as-is.',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 12),
            ...DemoDocument.values.map(
              (doc) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(_iconFor(doc.type)),
                title: Text(doc.displayName),
                onTap: () {
                  Navigator.of(context).pop();
                  onSelected(doc);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SelectedDocumentPreview extends StatelessWidget {
  const SelectedDocumentPreview({
    required this.document,
    required this.onClear,
    super.key,
  });

  final DemoDocument document;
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
                  _iconFor(document.type),
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  document.displayName,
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
