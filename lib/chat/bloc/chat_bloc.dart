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
        ChatModeToggled() => _onChatModeToggled(event, emit),
        ChatLiveSubmitted() => _onChatLiveSubmitted(event, emit),
        ChatNormalSubmitted() => _onChatNormalSubmitted(event, emit),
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

  void _onChatModeToggled(
    ChatModeToggled event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(useLive: !state.useLive));
  }

  Future<void> _onChatNormalSubmitted(
    ChatNormalSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(status: ChatStatus.loading));

    try {
      final newMessages = await _anthropicRepository.chat(
        messages: state.messages,
      );

      emit(
        state.copyWith(
          messages: newMessages,
          status: ChatStatus.idle,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: ChatStatus.failure));
    }
  }

  Future<void> _onChatLiveSubmitted(
    ChatLiveSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(status: ChatStatus.loading, liveText: ''));

    try {
      final buffer = StringBuffer();
      final toolCalls = <String>[];

      await emit.forEach<ChatStreamEvent>(
        _anthropicRepository.chatStream(messages: state.messages),
        onData: (streamEvent) {
          if (streamEvent is ChatStreamToolCallStartEvent) {
            toolCalls.add(streamEvent.name);

            return state.copyWith(
              status: ChatStatus.loading,
              liveToolCalls: List.unmodifiable(toolCalls),
            );
          }

          if (streamEvent is! ChatStreamTextEvent) return state;

          buffer.write(streamEvent.text);

          return state.copyWith(
            status: ChatStatus.loading,
            liveText: buffer.toString(),
          );
        },
        onError: (_, _) => state.copyWith(
          status: ChatStatus.failure,
          liveToolCalls: [],
        ),
      );

      final assistantText = buffer.toString();
      final updatedMessages = [
        ...state.messages,
        if (assistantText.isNotEmpty) InputMessage.assistant(assistantText),
      ];

      emit(
        state.copyWith(
          liveText: '',
          liveToolCalls: [],
          status: ChatStatus.idle,
          messages: updatedMessages,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: ChatStatus.failure, liveToolCalls: []));
    }
  }
}
