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
  ChatBloc({
    required AssetLoader assetLoader,
    required AnthropicRepository anthropicRepository,
  }) : _assetLoader = assetLoader,
       _anthropicRepository = anthropicRepository,
       super(const ChatState()) {
    on<TextSubmitted>(_onTextSubmitted);
    on<ImageSubmitted>(_onImageSubmitted);
    on<DocumentSubmitted>(_onDocumentSubmitted);
    on<ChatModeToggled>(_onChatModeToggled);
    on<ChatMessageReceived>(_onChatMessageReceived);
  }

  final AssetLoader _assetLoader;
  final AnthropicRepository _anthropicRepository;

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

  Future<void> _onTextSubmitted(
    TextSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    if (event.text.isEmpty) return;

    emit(
      state.copyWith(
        status: ChatStatus.submitting,
        messages: [...state.messages, InputMessage.user(event.text)],
        extraTools: const [],
      ),
    );
    emit(state.copyWith(status: ChatStatus.idle));
  }

  Future<void> _onImageSubmitted(
    ImageSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    final byteData = await _assetLoader(event.image.assetPath);
    final bytes = byteData.buffer.asUint8List();

    final userMessage = InputMessage.userBlocks([
      InputContentBlock.image(
        ImageSource.base64(
          data: base64Encode(bytes),
          mediaType: ImageMediaType.png,
        ),
      ),
      if (event.text.isNotEmpty) InputContentBlock.text(event.text),
    ]);

    emit(
      state.copyWith(
        status: ChatStatus.submitting,
        messages: [...state.messages, userMessage],
        extraTools: const [],
      ),
    );

    emit(state.copyWith(status: ChatStatus.idle));
  }

  Future<void> _onDocumentSubmitted(
    DocumentSubmitted event,
    Emitter<ChatState> emit,
  ) async {
    final byteData = await _assetLoader(event.document.assetPath);
    final bytes = byteData.buffer.asUint8List();

    final InputMessage userMessage;
    var extraTools = <ToolDefinition>[];

    switch (event.document.type) {
      case DocumentType.pdf:
        userMessage = InputMessage.userBlocks([
          InputContentBlock.document(
            DocumentSource.base64Pdf(base64Encode(bytes)),
            title: event.document.displayName,
            citations: const RequestCitationsConfig(),
          ),
          if (event.text.isNotEmpty) InputContentBlock.text(event.text),
        ]);
      case DocumentType.csv:
        final fileMetadata = await _anthropicRepository.uploadFile(
          bytes: bytes,
          fileName: event.document.displayName,
        );
        userMessage = InputMessage.userBlocks([
          if (event.text.isNotEmpty) InputContentBlock.text(event.text),
          InputContentBlock.containerUpload(fileId: fileMetadata.id),
        ]);
        extraTools = [
          ToolDefinition.builtIn(
            BuiltInTool.codeExecution(type: 'code_execution_20260120'),
          ),
        ];
    }

    emit(
      state.copyWith(
        status: ChatStatus.submitting,
        messages: [...state.messages, userMessage],
        extraTools: extraTools,
      ),
    );

    emit(state.copyWith(status: ChatStatus.idle, extraTools: const []));
  }
}
