import 'package:anthropic_repository/anthropic_repository.dart';
import 'package:building_with_claude_api_flutter/app/app.dart';
import 'package:building_with_claude_api_flutter/bootstrap.dart';

Future<void> main() async {
  final anthropicClient = AnthropicClient(
    config: const AnthropicConfig(
      authProvider: ApiKeyProvider(
        String.fromEnvironment('ANTHROPIC_API_KEY'),
      ),
    ),
  );

  final anthropicRepository = AnthropicRepository(
    client: anthropicClient,
    // systemPrompt: '''
    // You are a patient math tuthor.
    // Do not directly answer a student's question.
    // Guide them through a solution step by step.
    // ''',
  );

  await bootstrap(
    () => App(
      anthropicRepository: anthropicRepository,
    ),
  );
}
