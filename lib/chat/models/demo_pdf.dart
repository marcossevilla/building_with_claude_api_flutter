enum DemoPdf {
  earth(
    'assets/pdf/earth.pdf',
    'Earth',
    'Summarize this document.',
  )
  ;

  const DemoPdf(
    this.assetPath,
    this.displayName,
    this.suggestedPrompt,
  );

  final String assetPath;
  final String displayName;
  final String suggestedPrompt;
}
