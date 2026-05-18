// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'save_article_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaveArticleMeta _$SaveArticleMetaFromJson(Map<String, dynamic> json) =>
    SaveArticleMeta(
      wordCount: (json['word_count'] as num).toInt(),
      review: json['review'] as String,
    );

Map<String, dynamic> _$SaveArticleMetaToJson(SaveArticleMeta instance) =>
    <String, dynamic>{
      'word_count': instance.wordCount,
      'review': instance.review,
    };

SaveArticleInput _$SaveArticleInputFromJson(Map<String, dynamic> json) =>
    SaveArticleInput(
      abstract: json['abstract'] as String,
      meta: SaveArticleMeta.fromJson(json['meta'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SaveArticleInputToJson(SaveArticleInput instance) =>
    <String, dynamic>{'abstract': instance.abstract, 'meta': instance.meta};
