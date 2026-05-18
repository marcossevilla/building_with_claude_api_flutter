import 'package:json_annotation/json_annotation.dart';

part 'save_article_input.g.dart';

/// {@template save_article_meta}
/// Metadata for the `save_article` tool input.
/// {@endtemplate}
@JsonSerializable()
class SaveArticleMeta {
  /// {@macro save_article_meta}
  const SaveArticleMeta({
    required this.wordCount,
    required this.review,
  });

  /// Creates a [SaveArticleMeta] from a JSON [map].
  factory SaveArticleMeta.fromJson(Map<String, dynamic> map) =>
      _$SaveArticleMetaFromJson(map);

  /// Word count of the article.
  @JsonKey(name: 'word_count')
  final int wordCount;

  /// Eight sentence review of the paper.
  final String review;

  /// Converts this meta to a JSON map.
  Map<String, dynamic> toJson() => _$SaveArticleMetaToJson(this);
}

/// {@template save_article_input}
/// Input model for the `save_article` tool.
/// {@endtemplate}
@JsonSerializable()
class SaveArticleInput {
  /// {@macro save_article_input}
  const SaveArticleInput({
    required this.abstract,
    required this.meta,
  });

  /// Creates a [SaveArticleInput] from a JSON [map].
  factory SaveArticleInput.fromJson(Map<String, dynamic> map) =>
      _$SaveArticleInputFromJson(map);

  /// Abstract of the article. One short sentence max.
  final String abstract;

  /// Metadata associated with the article.
  final SaveArticleMeta meta;

  /// Converts this input to a JSON map.
  Map<String, dynamic> toJson() => _$SaveArticleInputToJson(this);
}
