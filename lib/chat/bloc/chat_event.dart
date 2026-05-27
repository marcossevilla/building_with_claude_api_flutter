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

final class DocumentSubmitted extends ChatSubmitted {
  const DocumentSubmitted({required this.document, super.text = ''});

  final DemoDocument document;
}
