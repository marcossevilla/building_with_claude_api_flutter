import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required AnthropicRepository anthropicRepository,
  }) : _anthropicRepository = anthropicRepository,
       super(const ChatState()) {
    on<ChatEvent>(
      (event, emit) => switch (event) {
        MessageAdded() => _onMessageAdded(event, emit),
        ChatSubmitted() => _onChatSubmitted(event, emit),
      },
      transformer: sequential(),
    );
  }

  final AnthropicRepository _anthropicRepository;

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

  Future<void> _onChatSubmitted(
    ChatSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(status: ChatStatus.loading));

    try {
      final response = await _anthropicRepository.chat(
        messages: state.messages,
      );

      emit(
        state.copyWith(
          messages: [
            ...state.messages,
            InputMessage.assistant(response),
          ],
          status: ChatStatus.idle,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: ChatStatus.failure));
    }
  }
}
