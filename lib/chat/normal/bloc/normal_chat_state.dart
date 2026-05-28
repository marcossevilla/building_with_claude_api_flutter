part of 'normal_chat_bloc.dart';

enum NormalChatStatus { idle, loading, failure }

class NormalChatState {
  const NormalChatState({
    this.status = NormalChatStatus.idle,
    this.citations = const [],
    this.fileImages = const [],
    this.assistantMessages = const [],
  });

  final NormalChatStatus status;
  final List<Citation> citations;
  final List<Uint8List> fileImages;
  final List<InputMessage> assistantMessages;

  NormalChatState copyWith({
    NormalChatStatus? status,
    List<Citation>? citations,
    List<Uint8List>? fileImages,
    List<InputMessage>? assistantMessages,
  }) {
    return NormalChatState(
      status: status ?? this.status,
      citations: citations ?? this.citations,
      fileImages: fileImages ?? this.fileImages,
      assistantMessages: assistantMessages ?? this.assistantMessages,
    );
  }
}
