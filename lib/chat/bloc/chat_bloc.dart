import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc/bloc.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc() : super(const ChatState()) {
    on<MessageAdded>(_onMessageAdded);
    on<ChatModeToggled>(_onChatModeToggled);
  }

  void _onMessageAdded(
    MessageAdded event,
    Emitter<ChatState> emit,
  ) {
    final message = switch (event.type) {
      InputMessageType.user => InputMessage.user(event.message),
      InputMessageType.assistant => InputMessage.assistant(event.message),
    };

    emit(
      state.copyWith(
        messages: [...state.messages, message],
      ),
    );
  }

  void _onChatModeToggled(
    ChatModeToggled event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(useLive: !state.useLive));
  }
}
