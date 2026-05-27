import 'dart:async';

import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:flutter/widgets.dart';

export 'chat_input.dart';
export 'chat_mode_toggle.dart';
export 'citations_bubble.dart';
export 'document_picker_button.dart';
export 'fullscreen_image_viewer.dart';
export 'image_picker_button.dart';
export 'message_bubble.dart';
export 'tool_call_bubble.dart';
export 'tool_result_bubble.dart';

extension InputMessageX on InputMessage {
  bool get isToolResultMessage {
    if (content is BlocksMessageContent) {
      final blocks = (content as BlocksMessageContent).blocks;
      return blocks.isNotEmpty &&
          blocks.every((b) => b is ToolResultInputBlock);
    }
    return false;
  }

  bool get hasToolUseBlocks {
    if (content is BlocksMessageContent) {
      return (content as BlocksMessageContent).blocks.any(
        (b) => b is ToolUseInputBlock,
      );
    }
    return false;
  }
}

extension ScrollControllerX on ScrollController {
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (hasClients) {
        unawaited(
          animateTo(
            position.maxScrollExtent,
            curve: Curves.easeOut,
            duration: const Duration(milliseconds: 300),
          ),
        );
      }
    });
  }
}
