import 'package:building_with_claude_api_flutter/chat/models/demo_document.dart';
import 'package:building_with_claude_api_flutter/chat/models/demo_image.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/chat_input.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/document_picker_button.dart';
import 'package:building_with_claude_api_flutter/chat/widgets/image_picker_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/helpers.dart';

void main() {
  group(ChatInput, () {
    late TextEditingController controller;

    setUp(() {
      controller = TextEditingController();
    });

    tearDown(() {
      controller.dispose();
    });

    Widget buildSubject({
      bool isLoading = false,
      DemoImage? selectedImage,
      DemoDocument? selectedDocument,
      VoidCallback? onSubmit,
      ValueChanged<DemoImage>? onImageSelected,
      VoidCallback? onImageCleared,
      ValueChanged<DemoDocument>? onDocumentSelected,
      VoidCallback? onDocumentCleared,
    }) {
      return Scaffold(
        body: ChatInput(
          controller: controller,
          isLoading: isLoading,
          onSubmit: onSubmit ?? () {},
          onImageSelected: onImageSelected ?? (_) {},
          onImageCleared: onImageCleared ?? () {},
          onDocumentSelected: onDocumentSelected ?? (_) {},
          onDocumentCleared: onDocumentCleared ?? () {},
          selectedImage: selectedImage,
          selectedDocument: selectedDocument,
        ),
      );
    }

    group('ImagePickerButton', () {
      testWidgets('renders', (tester) async {
        await tester.pumpApp(buildSubject());

        expect(find.byType(ImagePickerButton), findsOneWidget);
      });

      testWidgets('is enabled when isLoading is false', (tester) async {
        await tester.pumpApp(buildSubject());

        final button = tester.widget<ImagePickerButton>(
          find.byType(ImagePickerButton),
        );
        expect(button.enabled, isTrue);
      });

      testWidgets('is disabled when isLoading is true', (tester) async {
        await tester.pumpApp(buildSubject(isLoading: true));

        final button = tester.widget<ImagePickerButton>(
          find.byType(ImagePickerButton),
        );
        expect(button.enabled, isFalse);
      });

      testWidgets('opens ImagePickerSheet on tap', (tester) async {
        // A taller viewport prevents the GridView inside ImagePickerSheet
        // from overflowing in the constrained test environment.
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpApp(buildSubject());

        await tester.tap(find.byType(ImagePickerButton));
        await tester.pumpAndSettle();

        expect(find.byType(ImagePickerSheet), findsOneWidget);
      });

      testWidgets(
        'calls onImageSelected when an image is picked',
        (tester) async {
          tester.view.physicalSize = const Size(1080, 2400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          DemoImage? pickedImage;

          await tester.pumpApp(
            buildSubject(onImageSelected: (image) => pickedImage = image),
          );

          await tester.tap(find.byType(ImagePickerButton));
          await tester.pumpAndSettle();

          await tester.tap(
            find
                .descendant(
                  of: find.byType(ImagePickerSheet),
                  matching: find.byType(GestureDetector),
                )
                .first,
            warnIfMissed: false,
          );
          await tester.pumpAndSettle();

          expect(pickedImage, equals(DemoImage.values.first));
        },
      );
    });

    group('DocumentPickerButton', () {
      testWidgets('renders', (tester) async {
        await tester.pumpApp(buildSubject());
        expect(find.byType(DocumentPickerButton), findsOneWidget);
      });

      testWidgets('is enabled when isLoading is false', (tester) async {
        await tester.pumpApp(buildSubject());
        final button = tester.widget<DocumentPickerButton>(
          find.byType(DocumentPickerButton),
        );
        expect(button.enabled, isTrue);
      });

      testWidgets('is disabled when isLoading is true', (tester) async {
        await tester.pumpApp(buildSubject(isLoading: true));
        final button = tester.widget<DocumentPickerButton>(
          find.byType(DocumentPickerButton),
        );
        expect(button.enabled, isFalse);
      });

      testWidgets('opens DocumentPickerSheet on tap', (tester) async {
        await tester.pumpApp(buildSubject());
        await tester.tap(find.byType(DocumentPickerButton));
        await tester.pumpAndSettle();
        expect(find.byType(DocumentPickerSheet), findsOneWidget);
      });

      testWidgets(
        'calls onDocumentSelected when a document is picked',
        (tester) async {
          DemoDocument? pickedDocument;

          await tester.pumpApp(
            buildSubject(
              onDocumentSelected: (doc) => pickedDocument = doc,
            ),
          );

          await tester.tap(find.byType(DocumentPickerButton));
          await tester.pumpAndSettle();

          await tester.tap(
            find
                .descendant(
                  of: find.byType(DocumentPickerSheet),
                  matching: find.byType(ListTile),
                )
                .first,
          );
          await tester.pumpAndSettle();

          expect(pickedDocument, equals(DemoDocument.values.first));
        },
      );
    });

    group('image preview', () {
      testWidgets('is hidden when selectedImage is null', (tester) async {
        await tester.pumpApp(buildSubject());

        expect(find.byIcon(Icons.close), findsNothing);
      });

      testWidgets('is shown when selectedImage is set', (tester) async {
        await tester.pumpApp(buildSubject(selectedImage: DemoImage.prop1));
        await tester.pump();

        expect(find.byIcon(Icons.close), findsOneWidget);
      });

      testWidgets('calls onImageCleared when the close button is tapped', (
        tester,
      ) async {
        var cleared = false;

        await tester.pumpApp(
          buildSubject(
            selectedImage: DemoImage.prop1,
            onImageCleared: () => cleared = true,
          ),
        );
        await tester.pump();

        await tester.tap(find.byIcon(Icons.close));

        expect(cleared, isTrue);
      });
    });

    group('document preview', () {
      testWidgets('is hidden when selectedDocument is null', (tester) async {
        await tester.pumpApp(buildSubject());
        expect(find.byType(SelectedDocumentPreview), findsNothing);
      });

      testWidgets('is shown when selectedDocument is set', (tester) async {
        await tester.pumpApp(
          buildSubject(selectedDocument: DemoDocument.earth),
        );
        await tester.pump();
        expect(find.byType(SelectedDocumentPreview), findsOneWidget);
      });

      testWidgets(
        'calls onDocumentCleared when the close button is tapped',
        (tester) async {
          var cleared = false;

          await tester.pumpApp(
            buildSubject(
              selectedDocument: DemoDocument.earth,
              onDocumentCleared: () => cleared = true,
            ),
          );
          await tester.pump();

          await tester.tap(find.byIcon(Icons.close));
          expect(cleared, isTrue);
        },
      );
    });

    group('send button', () {
      testWidgets('calls onSubmit when tapped and not loading', (tester) async {
        var submitted = false;

        await tester.pumpApp(
          buildSubject(onSubmit: () => submitted = true),
        );

        await tester.tap(find.byIcon(Icons.send));

        expect(submitted, isTrue);
      });

      testWidgets('is disabled when isLoading is true', (tester) async {
        await tester.pumpApp(buildSubject(isLoading: true));

        final button = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.send),
        );
        expect(button.onPressed, isNull);
      });
    });

    group('text field', () {
      testWidgets('calls onSubmit on keyboard send when not loading', (
        tester,
      ) async {
        var submitted = false;

        await tester.pumpApp(
          buildSubject(onSubmit: () => submitted = true),
        );

        await tester.showKeyboard(find.byType(TextField));
        await tester.testTextInput.receiveAction(TextInputAction.send);

        expect(submitted, isTrue);
      });

      testWidgets('does not call onSubmit on keyboard send when loading', (
        tester,
      ) async {
        var submitted = false;

        await tester.pumpApp(
          buildSubject(isLoading: true, onSubmit: () => submitted = true),
        );

        // TextField.onSubmitted is null when loading, so no submission fires.
        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(textField.onSubmitted, isNull);
        expect(submitted, isFalse);
      });
    });
  });
}
