import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:flutter/material.dart';

class CitationsBubble extends StatefulWidget {
  const CitationsBubble({required this.citations, super.key});

  final List<Citation> citations;

  @override
  State<CitationsBubble> createState() => _CitationsBubbleState();
}

class _CitationsBubbleState extends State<CitationsBubble> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final count = widget.citations.length;
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => isExpanded = !isExpanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.format_quote,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$count ${count == 1 ? 'source' : 'sources'}',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded) ...[
              Divider(
                height: 1,
                color: colorScheme.outlineVariant,
              ),
              ...widget.citations.indexed.map(
                (pair) => CitationItem(
                  index: pair.$1,
                  isLast: pair.$1 == widget.citations.length - 1,
                  citation: pair.$2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CitationItem extends StatelessWidget {
  @visibleForTesting
  const CitationItem({
    required this.index,
    required this.isLast,
    required this.citation,
    super.key,
  });

  final int index;
  final bool isLast;
  final Citation citation;

  String get title => switch (citation) {
    CharLocationCitation(:final documentTitle) =>
      documentTitle ?? 'Document ${index + 1}',
    PageLocationCitation(:final documentTitle) =>
      documentTitle ?? 'Document ${index + 1}',
    ContentBlockLocationCitation(:final documentTitle) =>
      documentTitle ?? 'Document ${index + 1}',
    WebSearchResultLocationCitation(:final title) =>
      title ?? 'Web source ${index + 1}',
    SearchResultLocationCitation(:final title) =>
      title ?? 'Search result ${index + 1}',
    UnknownCitation() => 'Source ${index + 1}',
  };

  String get citedText => switch (citation) {
    CharLocationCitation(:final citedText) => citedText,
    PageLocationCitation(:final citedText) => citedText,
    ContentBlockLocationCitation(:final citedText) => citedText,
    WebSearchResultLocationCitation(:final citedText) => citedText,
    SearchResultLocationCitation(:final citedText) => citedText,
    UnknownCitation() => '',
  };

  String? get locationLabel => switch (citation) {
    CharLocationCitation(:final startCharIndex, :final endCharIndex) =>
      'chars $startCharIndex–$endCharIndex',
    PageLocationCitation(:final startPageNumber, :final endPageNumber) =>
      startPageNumber == endPageNumber
          ? 'p. $startPageNumber'
          : 'pp. $startPageNumber–$endPageNumber',
    ContentBlockLocationCitation(
      :final startBlockIndex,
      :final endBlockIndex,
    ) =>
      'blocks $startBlockIndex–$endBlockIndex',
    WebSearchResultLocationCitation(:final url) => url,
    SearchResultLocationCitation(:final source) => source,
    UnknownCitation() => null,
  };

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    final colorScheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: Text(
            title,
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              citedText,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (locationLabel != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Text(
              locationLabel!,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.outline,
              ),
            ),
          ),
        if (!isLast) Divider(height: 1, color: colorScheme.outlineVariant),
      ],
    );
  }
}
