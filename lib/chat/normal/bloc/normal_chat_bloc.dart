import 'dart:typed_data';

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
    emit(const NormalChatState(status: NormalChatStatus.loading));

    try {
      final result = await _anthropicRepository.chat(
        messages: event.messages,
        maxTokens: event.maxTokens,
        extraTools: event.extraTools.isNotEmpty ? event.extraTools : null,
      );

      final fileImages = await Future.wait(
        result.fileOutputIds.map(_anthropicRepository.downloadFile),
      );

      emit(
        NormalChatState(
          citations: result.citations,
          fileImages: fileImages,
          assistantMessages: result.messages
              .skip(event.messages.length)
              .toList(),
        ),
      );
    } on Exception {
      emit(const NormalChatState(status: NormalChatStatus.failure));
    }
  }
}
