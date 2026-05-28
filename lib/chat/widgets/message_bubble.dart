import 'dart:convert';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/fullscreen_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({required this.message, super.key});

  final InputMessage message;

  bool get isUser => message.role == MessageRole.user;

  String get text => switch (message.content) {
    TextMessageContent(:final text) => formatText(text),
    BlocksMessageContent(:final blocks) =>
      blocks
          .map(
            (b) => switch (b) {
              TextInputBlock(:final text) => formatText(text),
              _ => '',
            },
          )
          .where((s) => s.isNotEmpty)
          .join('\n'),
  };

  String formatText(String raw) {
    return raw.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  }

  bool get isStandaloneImage {
    if (isUser) return false;

    final blocks = switch (message.content) {
      BlocksMessageContent(:final blocks) => blocks,
      _ => const <InputContentBlock>[],
    };

    return blocks.isNotEmpty &&
        blocks.every((b) => b is ImageInputBlock) &&
        text.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    if (isStandaloneImage && message.content is BlocksMessageContent) {
      final content = message.content as BlocksMessageContent;
      final blocks = content.blocks.cast<ImageInputBlock>();
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...blocks.map(
            (block) => GeneratedImageView(
              imageProvider: switch (block.source) {
                UrlImageSource(:final url) => NetworkImage(url),
                Base64ImageSource(:final data) => MemoryImage(
                  base64Decode(data),
                ),
              },
            ),
          ),
        ],
      );
    }

    final size = MediaQuery.sizeOf(context);
    final colorScheme = context.colorScheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: size.width * .75),
        child: Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          color: isUser ? colorScheme.primary : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AttachmentPreviews(content: message.content),
                if (text.isNotEmpty && isUser)
                  Text(
                    text,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onPrimary,
                    ),
                  ),
                if (text.isNotEmpty && !isUser)
                  MarkdownBody(
                    data: text,
                    styleSheet: context.theme.markdownStyleSheet,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GeneratedImageView extends StatelessWidget {
  const GeneratedImageView({
    required this.imageProvider,
    super.key,
  });

  final ImageProvider imageProvider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Center(
        child: GestureDetector(
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FullscreenImageViewer(
                  imageProvider: imageProvider,
                ),
              ),
            );
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.colorScheme.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image(
                image: imageProvider,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AttachmentPreviews extends StatelessWidget {
  const AttachmentPreviews({required this.content, super.key});

  final MessageContent content;

  List<InputContentBlock> get blocks => switch (content) {
    BlocksMessageContent(:final blocks) => blocks,
    _ => [],
  };

  Iterable<Widget?> get previews => blocks.map(
    (block) => switch (block) {
      ImageInputBlock(:final source) => ImageAttachmentPreview(
        imageSource: source,
      ),
      DocumentInputBlock(:final title) => DocumentAttachmentPreview(
        title: title,
      ),
      ContainerUploadInputBlock() => const FileAttachmentPreview(),
      _ => null,
    },
  );

  @override
  Widget build(BuildContext context) {
    if (blocks.isEmpty || previews.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [...previews.nonNulls],
    );
  }
}

class ImageAttachmentPreview extends StatelessWidget {
  @visibleForTesting
  const ImageAttachmentPreview({required this.imageSource, super.key});

  final ImageSource imageSource;

  ImageProvider get imageProvider => switch (imageSource) {
    UrlImageSource(:final url) => NetworkImage(url),
    Base64ImageSource(:final data) => MemoryImage(base64Decode(data)),
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => FullscreenImageViewer(
                imageProvider: imageProvider,
              ),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image(
            fit: BoxFit.cover,
            image: imageProvider,
            width: 160,
            height: 160,
          ),
        ),
      ),
    );
  }
}

class FileAttachmentPreview extends StatelessWidget {
  @visibleForTesting
  const FileAttachmentPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        color: colorScheme.primaryContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: SizedBox(
            width: 136,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.attach_file,
                  size: 20,
                  color: colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'File',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DocumentAttachmentPreview extends StatelessWidget {
  @visibleForTesting
  const DocumentAttachmentPreview({required this.title, super.key});

  final String? title;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        color: colorScheme.primaryContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: SizedBox(
            width: 136,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.picture_as_pdf_outlined,
                  size: 20,
                  color: colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title ?? 'Document',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
