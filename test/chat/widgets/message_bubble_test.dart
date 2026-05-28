import 'dart:convert';
import 'dart:typed_data';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/helpers.dart';

// Known-good 1x1 transparent PNG — avoids image-decode errors in widget tests.
final Uint8List _kPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+'
  'M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  group('MessageBubble', () {
    testWidgets('renders user text aligned right', (tester) async {
      await tester.pumpApp(MessageBubble(message: InputMessage.user('Hi')));

      final align = tester.firstWidget<Align>(
        find.descendant(
          of: find.byType(MessageBubble),
          matching: find.byType(Align),
        ),
      );
      expect(align.alignment, Alignment.centerRight);
      expect(find.text('Hi'), findsOneWidget);
    });

    testWidgets('renders assistant text with MarkdownBody', (tester) async {
      await tester.pumpApp(
        MessageBubble(message: InputMessage.assistant('**Bold**')),
      );

      expect(find.byType(MarkdownBody), findsOneWidget);
    });

    testWidgets(
      'renders GeneratedImageView for standalone assistant image',
      (tester) async {
        final message = InputMessage.assistantBlocks([
          InputContentBlock.image(
            ImageSource.base64(
              data: base64Encode(_kPngBytes),
              mediaType: ImageMediaType.png,
            ),
          ),
        ]);

        await tester.pumpApp(MessageBubble(message: message));

        expect(find.byType(GeneratedImageView), findsOneWidget);
      },
    );

    testWidgets(
      'renders ImageAttachmentPreview for user message with image block',
      (tester) async {
        final message = InputMessage.userBlocks([
          InputContentBlock.image(
            ImageSource.base64(
              data: base64Encode(_kPngBytes),
              mediaType: ImageMediaType.png,
            ),
          ),
        ]);

        await tester.pumpApp(MessageBubble(message: message));

        expect(find.byType(ImageAttachmentPreview), findsOneWidget);
      },
    );

    testWidgets(
      'renders FileAttachmentPreview for user message with container upload',
      (tester) async {
        final message = InputMessage.userBlocks([
          InputContentBlock.containerUpload(fileId: 'file-123'),
        ]);

        await tester.pumpApp(MessageBubble(message: message));

        expect(find.byType(FileAttachmentPreview), findsOneWidget);
      },
    );

    testWidgets(
      'renders DocumentAttachmentPreview for user message with document block',
      (tester) async {
        final message = InputMessage.userBlocks([
          InputContentBlock.document(
            DocumentSource.base64Pdf(base64Encode(_kPngBytes)),
            title: 'report.pdf',
          ),
        ]);

        await tester.pumpApp(MessageBubble(message: message));

        expect(find.byType(DocumentAttachmentPreview), findsOneWidget);
      },
    );
  });

  group('ImageAttachmentPreview', () {
    testWidgets('renders with base64 image source', (tester) async {
      await tester.pumpApp(
        ImageAttachmentPreview(
          imageSource: ImageSource.base64(
            data: base64Encode(_kPngBytes),
            mediaType: ImageMediaType.png,
          ),
        ),
      );

      expect(find.byType(ImageAttachmentPreview), findsOneWidget);
    });
  });

  group('FileAttachmentPreview', () {
    testWidgets('renders File label', (tester) async {
      await tester.pumpApp(const FileAttachmentPreview());

      expect(find.text('File'), findsOneWidget);
    });
  });

  group('DocumentAttachmentPreview', () {
    testWidgets('renders provided title', (tester) async {
      await tester.pumpApp(
        const DocumentAttachmentPreview(title: 'report.pdf'),
      );

      expect(find.text('report.pdf'), findsOneWidget);
    });

    testWidgets('renders Document fallback when title is null', (tester) async {
      await tester.pumpApp(const DocumentAttachmentPreview(title: null));

      expect(find.text('Document'), findsOneWidget);
    });
  });
}
