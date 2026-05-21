import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';
import 'package:flutter/material.dart';

class PdfPickerButton extends StatelessWidget {
  const PdfPickerButton({
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  final bool enabled;
  final ValueChanged<DemoPdf> onSelected;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Attach document',
      icon: const Icon(Icons.picture_as_pdf_outlined),
      onPressed: enabled
          ? () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (_) => PdfPickerSheet(onSelected: onSelected),
            )
          : null,
    );
  }
}

class PdfPickerSheet extends StatelessWidget {
  @visibleForTesting
  const PdfPickerSheet({required this.onSelected, super.key});

  final ValueChanged<DemoPdf> onSelected;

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
            ...DemoPdf.values.map(
              (pdf) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: Text(pdf.displayName),
                onTap: () {
                  Navigator.of(context).pop();
                  onSelected(pdf);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
