import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:focusflow/app/router/app_router.dart';
import 'package:focusflow/features/agent_chat/presentation/viewmodels/chat_viewmodel.dart';

/// Sends [prompt] to the agent and opens the chat tab to show the work.
void askAgent(BuildContext context, WidgetRef ref, String prompt) {
  unawaited(ref.read(chatViewmodelProvider.notifier).sendMessage(prompt));
  context.go(AppRoutes.chat);
}
