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
    emit(state.copyWith(status: LiveChatStatus.loading, liveText: ''));

    try {
      final buffer = StringBuffer();
      final toolCalls = <String>[];

      await emit.forEach<ChatStreamEvent>(
        _anthropicRepository.chatStream(messages: event.messages),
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

      emit(
        state.copyWith(
          liveText: '',
          liveToolCalls: [],
          status: LiveChatStatus.idle,
          assistantText: buffer.toString(),
        ),
      );
    } on Exception {
      emit(state.copyWith(status: LiveChatStatus.failure, liveToolCalls: []));
    }
  }
}
