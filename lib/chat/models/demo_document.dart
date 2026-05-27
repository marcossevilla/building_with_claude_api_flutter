enum DocumentType { pdf, csv }

enum DemoDocument {
  earth(
    type: DocumentType.pdf,
    assetPath: 'assets/pdf/earth.pdf',
    displayName: 'Earth',
    suggestedPrompt: 'Summarize this document.',
  ),
  streaming(
    type: DocumentType.csv,
    assetPath: 'assets/csv/streaming.csv',
    displayName: 'streaming.csv',
    suggestedPrompt: '''
Run a detailed analysis to determine major drivers of churn.
Your final output should include at least one detailed plot summarizing your findings.''',
  )
  ;

  const DemoDocument({
    required this.type,
    required this.assetPath,
    required this.displayName,
    required this.suggestedPrompt,
  });

  final DocumentType type;
  final String assetPath;
  final String displayName;
  final String suggestedPrompt;
}
