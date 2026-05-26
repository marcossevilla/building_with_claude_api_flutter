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
    if (event is TextSubmitted && event.text.isEmpty) return;

    final bytes = switch (event) {
      TextSubmitted() => null,
      PdfSubmitted(:final pdf) => await _assetLoader(pdf.assetPath),
      ImageSubmitted(:final image) => await _assetLoader(image.assetPath),
    };

    final userMessage = switch (event) {
      TextSubmitted(:final text) => InputMessage.user(text),
      PdfSubmitted(:final pdf, :final text) => InputMessage.userBlocks([
        InputContentBlock.document(
          DocumentSource.base64Pdf(
            base64Encode(bytes!.buffer.asUint8List()),
          ),
          title: pdf.displayName,
          citations: const RequestCitationsConfig(),
        ),
        if (text.isNotEmpty) InputContentBlock.text(text),
      ]),
      ImageSubmitted(:final text) => InputMessage.userBlocks([
        InputContentBlock.image(
          ImageSource.base64(
            data: base64Encode(bytes!.buffer.asUint8List()),
            mediaType: ImageMediaType.png,
          ),
        ),
        if (text.isNotEmpty) InputContentBlock.text(text),
      ]),
    };

    emit(
      state.copyWith(
        status: ChatStatus.submitting,
        messages: [...state.messages, userMessage],
      ),
    );

    emit(state.copyWith(status: ChatStatus.idle));
  }
}
