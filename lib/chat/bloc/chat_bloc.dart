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
    on<ChatModeToggled>(_onChatModeToggled);
    on<ChatMessageReceived>(_onChatMessageReceived);
  }

  final AssetLoader _assetLoader;

  void _onChatModeToggled(
    ChatModeToggled event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(useLive: !state.useLive));
  }

  void _onChatMessageReceived(
    ChatMessageReceived event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(messages: [...state.messages, event.message]));
  }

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
            data: imageBase64,
            mediaType: ImageMediaType.png,
          ),
        ),
        if (event.text.isNotEmpty) InputContentBlock.text(event.text),
      ]);
    } else {
      userMessage = InputMessage.user(event.text);
    }

    emit(
      state.copyWith(
        status: ChatStatus.submitting,
        messages: [...state.messages, userMessage],
      ),
    );

    emit(state.copyWith(status: ChatStatus.idle));
  }
}
