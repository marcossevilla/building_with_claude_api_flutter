import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

part 'live_chat_event.dart';
part 'live_chat_state.dart';

class LiveChatBloc extends Bloc<LiveChatEvent, LiveChatState> {
  LiveChatBloc({
    required AnthropicRepository anthropicRepository,
  }) : _anthropicRepository = anthropicRepository,
       super(const LiveChatState()) {
    on<LiveChatSubmitted>(
      _onLiveChatSubmitted,
      transformer: sequential(),
    );
  }

  final AnthropicRepository _anthropicRepository;

  Future<void> _onLiveChatSubmitted(
    LiveChatSubmitted event,
    Emitter<LiveChatState> emit,
  ) async {
    // Append the user message immediately so the view can render it.
    final messagesWithUser = [...state.messages, event.message];

    emit(
      state.copyWith(
        status: LiveChatStatus.loading,
        messages: messagesWithUser,
        liveText: '',
      ),
    );

    try {
      final buffer = StringBuffer();
      final toolCalls = <String>[];

      await emit.forEach<ChatStreamEvent>(
        _anthropicRepository.chatStream(messages: messagesWithUser),
        onData: (streamEvent) {
          if (streamEvent is ChatStreamToolCallStartEvent) {
            toolCalls.add(streamEvent.name);
            return state.copyWith(
              status: LiveChatStatus.loading,
              liveToolCalls: List.unmodifiable(toolCalls),
            );
          }

          if (streamEvent is! ChatStreamTextEvent) return state;

          buffer.write(streamEvent.text);
          return state.copyWith(
            status: LiveChatStatus.loading,
            liveText: buffer.toString(),
          );
        },
        onError: (_, _) => state.copyWith(
          status: LiveChatStatus.failure,
          liveToolCalls: [],
        ),
      );

      // Streaming complete: commit the full assistant message to history.
      emit(
        state.copyWith(
          status: LiveChatStatus.idle,
          liveText: '',
          liveToolCalls: [],
          messages: [
            ...messagesWithUser,
            InputMessage.assistant(buffer.toString()),
          ],
        ),
      );
    } on Exception {
      emit(state.copyWith(status: LiveChatStatus.failure, liveToolCalls: []));
    }
  }
}
