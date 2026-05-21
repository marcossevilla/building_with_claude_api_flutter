part of 'chat_bloc.dart';

sealed class ChatEvent {
  const ChatEvent();
}

final class ChatModeToggled extends ChatEvent {
  const ChatModeToggled();
}

final class ChatSubmitted extends ChatEvent {
  const ChatSubmitted({required this.text, this.image});

  final String text;
  final DemoImage? image;
}
