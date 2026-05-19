import 'package:anthropic_repository/src/models/models.dart';
import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';

/// A tool definition for [saveArticle].
const saveArticleTool = Tool(
  name: 'save_article',
  description: 'Saves a scholarly journal article',
  eagerInputStreaming: true,
  inputSchema: InputSchema(
    properties: {
      'abstract': {
        'type': 'string',
        'description': 'Abstract of the article. One short sentence max',
      },
      'meta': {
        'type': 'object',
        'properties': {
          'word_count': {
            'type': 'integer',
            'description': 'Word count',
          },
          'review': {
            'type': 'string',
            'description': 'Eight sentence review of the paper',
          },
        },
        'required': ['word_count', 'review'],
      },
    },
    required: ['abstract', 'meta'],
  ),
);

/// Saves a scholarly journal article described by [input].
String saveArticle(SaveArticleInput input) {
  return 'Article saved: "${input.abstract}" '
      '(${input.meta.wordCount} words).';
}
