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
    emit(const LiveChatState(status: LiveChatStatus.loading));

    try {
      final buffer = StringBuffer();
      final toolCalls = <String>[];
      final citations = <Citation>[];

      await emit.forEach(
        _anthropicRepository.chatStream(messages: event.messages),
        onData: (chatStreamEvent) {
          if (chatStreamEvent is ChatStreamToolCallStartEvent) {
            toolCalls.add(chatStreamEvent.name);
            return state.copyWith(
              status: LiveChatStatus.loading,
              liveToolCalls: List.unmodifiable(toolCalls),
            );
          }

          if (chatStreamEvent is ChatStreamCitationEvent) {
            citations.add(chatStreamEvent.citation);
            return state;
          }

          if (chatStreamEvent is! ChatStreamTextEvent) return state;

          buffer.write(chatStreamEvent.text);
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
        LiveChatState(
          citations: citations,
          assistantMessage: InputMessage.assistant(buffer.toString()),
        ),
      );
    } on Exception {
      emit(state.copyWith(status: LiveChatStatus.failure, liveToolCalls: []));
    }
  }
}
