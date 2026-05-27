part of 'normal_chat_bloc.dart';

enum NormalChatStatus { idle, loading, failure }

class NormalChatState {
  const NormalChatState({
    this.status = NormalChatStatus.idle,
    this.citations = const [],
    this.assistantMessage,
    this.fileImages = const [],
  });

  final NormalChatStatus status;
  final List<Citation> citations;
  final InputMessage? assistantMessage;
  final List<Uint8List> fileImages;

  NormalChatState copyWith({
    NormalChatStatus? status,
    List<Citation>? citations,
    InputMessage? assistantMessage,
    List<Uint8List>? fileImages,
  }) {
    return NormalChatState(
      status: status ?? this.status,
      citations: citations ?? this.citations,
      assistantMessage: assistantMessage ?? this.assistantMessage,
      fileImages: fileImages ?? this.fileImages,
    );
  }
}
