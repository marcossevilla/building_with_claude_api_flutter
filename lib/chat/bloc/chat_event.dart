part of 'chat_bloc.dart';

sealed class ChatEvent {
  const ChatEvent();
}

/// Submits a user message, optionally with an attached [DemoImage].
///
/// The bloc handler is responsible for loading and encoding the image;
/// the UI only passes the [DemoImage] enum value and the typed text.
final class ChatSubmitted extends ChatEvent {
  const ChatSubmitted({required this.text, this.image});

  final String text;
  final DemoImage? image;
}

final class AssistantMessageAdded extends ChatEvent {
  const AssistantMessageAdded(this.text);

  final String text;
}

final class ChatModeToggled extends ChatEvent {
  const ChatModeToggled();
}
