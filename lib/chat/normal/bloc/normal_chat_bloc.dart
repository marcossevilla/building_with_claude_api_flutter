import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

part 'normal_chat_event.dart';
part 'normal_chat_state.dart';

class NormalChatBloc extends Bloc<NormalChatEvent, NormalChatState> {
  NormalChatBloc({
    required AnthropicRepository anthropicRepository,
  }) : _anthropicRepository = anthropicRepository,
       super(const NormalChatState()) {
    on<NormalChatSubmitted>(
      _onNormalChatSubmitted,
      transformer: sequential(),
    );
  }

  final AnthropicRepository _anthropicRepository;

  Future<void> _onNormalChatSubmitted(
    NormalChatSubmitted event,
    Emitter<NormalChatState> emit,
  ) async {
    emit(state.copyWith(status: NormalChatStatus.loading));

    try {
      // The repository returns the full updated history (user + assistant).
      final updatedMessages = await _anthropicRepository.chat(
        messages: [...state.messages, event.message],
      );

      emit(
        state.copyWith(
          status: NormalChatStatus.idle,
          messages: updatedMessages,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: NormalChatStatus.failure));
    }
  }
}
