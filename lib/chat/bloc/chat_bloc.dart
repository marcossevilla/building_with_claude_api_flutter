import 'dart:convert';
import 'dart:typed_data';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:building_with_claude_api_flutter/chat/models/models.dart';

part 'chat_event.dart';
part 'chat_state.dart';

/// Signature for a function that loads a raw asset by its [key].
typedef AssetLoader = Future<ByteData> Function(String key);

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({required AssetLoader assetLoader})
    : _assetLoader = assetLoader,
      super(const ChatState()) {
    on<ChatSubmitted>(_onChatSubmitted);
    on<AssistantMessageAdded>(_onAssistantMessageAdded);
    on<ChatModeToggled>(_onChatModeToggled);
  }

  final AssetLoader _assetLoader;

  Future<void> _onChatSubmitted(
    ChatSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    if (event.text.isEmpty && event.image == null) return;

    final InputMessage userMessage;

    if (event.image case final image?) {
      final byteData = await _assetLoader(image.assetPath);
      final imageBase64 = base64Encode(byteData.buffer.asUint8List());
      userMessage = InputMessage.userBlocks([
        InputContentBlock.image(
          ImageSource.base64(
            mediaType: ImageMediaType.png,
            data: imageBase64,
          ),
        ),
        if (event.text.isNotEmpty) InputContentBlock.text(event.text),
      ]);
    } else {
      userMessage = InputMessage.user(event.text);
    }

    emit(
      state.copyWith(
        messages: [...state.messages, userMessage],
        status: ChatStatus.submitting,
      ),
    );
    // Reset status so the next submission triggers the listener again.
    emit(state.copyWith(status: ChatStatus.idle));
  }

  void _onAssistantMessageAdded(
    AssistantMessageAdded event,
    Emitter<ChatState> emit,
  ) {
    emit(
      state.copyWith(
        messages: [...state.messages, InputMessage.assistant(event.text)],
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
