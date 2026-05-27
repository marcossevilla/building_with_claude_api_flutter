part of 'chat_bloc.dart';

sealed class ChatEvent {
  const ChatEvent();
}

final class ChatModeToggled extends ChatEvent {
  const ChatModeToggled();
}

final class ChatMessageReceived extends ChatEvent {
  const ChatMessageReceived({required this.message});

  final InputMessage message;
}

final class FileImageReceived extends ChatEvent {
  const FileImageReceived({required this.bytes});

  final Uint8List bytes;
}

sealed class ChatSubmitted extends ChatEvent {
  const ChatSubmitted({required this.text});

  final String text;
}

final class TextSubmitted extends ChatSubmitted {
  const TextSubmitted({required super.text});
}

final class ImageSubmitted extends ChatSubmitted {
  const ImageSubmitted({required this.image, super.text = ''});

  final DemoImage image;
}

final class DocumentAttached extends ChatSubmitted {
  const DocumentAttached({required this.document, super.text = ''});

  final DemoDocument document;
}

final class DocumentUploaded extends ChatSubmitted {
  const DocumentUploaded({required this.document, super.text = ''});

  final DemoDocument document;
}
