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
        extraTools: event.extraTools.isNotEmpty ? event.extraTools : null,
        maxTokens: event.maxTokens,
      );

      final fileImages = <Uint8List>[];
      for (final fileId in result.fileOutputIds) {
        fileImages.add(
          await _anthropicRepository.downloadFile(fileId: fileId),
        );
      }

      emit(
        NormalChatState(
          citations: result.citations,
          assistantMessage: result.messages.last,
          fileImages: fileImages,
        ),
      );
    } on Exception {
      emit(const NormalChatState(status: NormalChatStatus.failure));
    }
  }
}
