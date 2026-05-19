import 'package:anthropic_repository/src/models/models.dart';

import 'package:anthropic_sdk_dart/anthropic_sdk_dart.dart';

/// A tool definition for [shortArticle].
///
/// Constrains the review field to a single short sentence
/// instead of eight.
const shortArticleTool = Tool(
  name: 'short_article',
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
            'description': 'Review of paper. One short sentence max',
          },
        },
        'required': ['word_count', 'review'],
      },
    },
    required: ['abstract', 'meta'],
  ),
);

/// Saves a short scholarly journal article described by [input].
String shortArticle(SaveArticleInput input) {
  return 'Short article saved: "${input.abstract}" '
      '(${input.meta.wordCount} words).';
}
