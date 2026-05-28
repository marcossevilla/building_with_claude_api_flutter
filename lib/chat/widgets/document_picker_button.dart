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
    final textTheme = context.textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select a demo document',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'A suggested prompt will be pre-filled — edit it or send as-is.',
              style: textTheme.bodySmall,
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
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          SizedBox.square(
            dimension: 80,
            child: Card(
              color: colorScheme.surfaceContainerHighest,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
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
                    style: context.textTheme.labelSmall,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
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
