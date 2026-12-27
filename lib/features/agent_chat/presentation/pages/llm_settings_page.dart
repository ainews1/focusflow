import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/core/l10n/l10n.dart';
import 'package:focusflow/features/agent_chat/data/datasources/agent_memory.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';
import 'package:focusflow/shared/widgets/content_width.dart';

/// Provider, model, API keys and what the agent remembers.
class LlmSettingsPage extends StatefulWidget {
  const LlmSettingsPage({super.key});

  @override
  State<LlmSettingsPage> createState() => _LlmSettingsPageState();
}

class _LlmSettingsPageState extends State<LlmSettingsPage> {
  late final ChatApiService _service = getIt<ChatApiService>();
  late final AgentMemory _memory = getIt<AgentMemory>();
  final Map<LlmProviderType, bool> _hasKey = {};
  List<String>? _fetchedModels;
  bool _loadingModels = false;

  @override
  void initState() {
    super.initState();
    _loadKeyStatus();
  }

  Future<void> _loadKeyStatus() async {
    for (final type in LlmProviderType.values) {
      _hasKey[type] = await _service.hasApiKey(type);
    }
    if (mounted) setState(() {});
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _selectProvider(LlmProviderType type) async {
    await _service.setProvider(type);
    if (mounted) setState(() => _fetchedModels = null);
  }

  Future<void> _selectModel(String model) async {
    await _service.setModel(model);
    if (mounted) setState(() {});
  }

  Future<void> _fetchModels() async {
    setState(() => _loadingModels = true);
    final provider = _service.selectedProviderType;
    try {
      final models = await _service.listModels();
      if (!mounted || provider != _service.selectedProviderType) return;
      setState(() => _fetchedModels = models);
      if (models.isEmpty) _snack(context.l10n.noModels);
    } on LlmException catch (e) {
      if (mounted) _snack(e.message);
    } catch (e) {
      if (mounted) _snack(context.l10n.loadModelsFailed('$e'));
    } finally {
      if (mounted) setState(() => _loadingModels = false);
    }
  }

  Future<String?> _ask({
    required String title,
    required String label,
    bool secret = false,
    String? link,
    bool canRemove = false,
  }) {
    var value = '';
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (link != null)
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse(link)),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: Text(context.l10n.getKey),
              ),
            TextField(
              autofocus: true,
              obscureText: secret,
              decoration: InputDecoration(labelText: label),
              onChanged: (text) => value = text.trim(),
              onSubmitted: (_) => Navigator.pop(context, value),
            ),
          ],
        ),
        actions: [
          if (canRemove)
            TextButton(
              onPressed: () => Navigator.pop(context, ''),
              child: Text(
                context.l10n.removeKey,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            // An empty field means "no change", not "delete".
            onPressed: () =>
                Navigator.pop(context, value.isEmpty ? null : value),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
  }

  /// [select] switches to [type] once its key is saved. Without it the switch
  /// happens only if the current provider cannot answer yet.
  Future<void> _editKey(LlmProviderType type, {bool select = false}) async {
    final config = llmProviderConfigs[type]!;
    final result = await _ask(
      title: context.l10n.providerApiKey(config.displayName),
      label: (_hasKey[type] ?? false)
          ? context.l10n.replaceKey
          : context.l10n.apiKey,
      secret: true,
      link: config.apiKeyUrl,
      canRemove: _hasKey[type] ?? false,
    );
    if (result == null) return;
    await _service.saveApiKey(type, result);
    if (result.isNotEmpty && (select || !await _service.hasApiKey())) {
      await _selectProvider(type);
    }
    await _loadKeyStatus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = _service.selectedProviderType;
    final model = _service.selectedModel;
    final models =
        _fetchedModels ?? llmProviderConfigs[selected]!.availableModels;
    final facts = _memory.facts;

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
          child: Text(text, style: theme.textTheme.titleSmall),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.aiSettings)),
      body: ContentWidth(
        maxWidth: 640,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            heading(context.l10n.provider),
            Card(
              child: Column(
                children: [
                  for (final type in availableProviders)
                    ListTile(
                      selected: type == selected,
                      leading: Icon(
                        type == selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                      ),
                      title: Text(llmProviderConfigs[type]!.displayName),
                      subtitle: Text(
                        !llmProviderConfigs[type]!.requiresApiKey
                            ? context.l10n.runsLocally
                            : (_hasKey[type] ?? false)
                                ? context.l10n.keySaved
                                : context.l10n.noKeyYet,
                      ),
                      trailing: llmProviderConfigs[type]!.requiresApiKey
                          ? IconButton(
                              icon: Icon(
                                (_hasKey[type] ?? false)
                                    ? Icons.key
                                    : Icons.add,
                              ),
                              tooltip: context.l10n.apiKey,
                              onPressed: () => _editKey(type, select: true),
                            )
                          : null,
                      onTap: () => _selectProvider(type),
                    ),
                ],
              ),
            ),
            heading(context.l10n.model),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in {model, ...models})
                  ChoiceChip(
                    label: Text(id),
                    selected: id == model,
                    onSelected: (_) => _selectModel(id),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _loadingModels ? null : _fetchModels,
                  icon: _loadingModels
                      ? const SizedBox.square(
                          dimension: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 18),
                  label: Text(context.l10n.loadModels),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final id = await _ask(
                      title: context.l10n.customModel,
                      label: context.l10n.modelId,
                    );
                    if (id != null && id.isNotEmpty) await _selectModel(id);
                  },
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(context.l10n.typeModelId),
                ),
              ],
            ),
            heading(context.l10n.memory),
            Card(
              child: facts.isEmpty
                  ? ListTile(
                      leading: const Icon(Icons.bookmark_border),
                      title: Text(context.l10n.memoryEmpty),
                      subtitle: Text(context.l10n.memoryHint),
                    )
                  : Column(
                      children: [
                        for (final fact in facts)
                          ListTile(
                            title: Text(fact.text),
                            trailing: IconButton(
                              icon: const Icon(Icons.close),
                              tooltip: context.l10n.forget,
                              onPressed: () async {
                                await _memory.remove(fact.id);
                                if (mounted) setState(() {});
                              },
                            ),
                          ),
                      ],
                    ),
            ),
            heading(context.l10n.voiceInput),
            Card(
              child: ListTile(
                leading: Icon(Icons.mic, color: scheme.primary),
                title: const Text('Groq Whisper'),
                subtitle: Text(
                  (_hasKey[LlmProviderType.groq] ?? false)
                      ? context.l10n.voiceEnabled
                      : context.l10n.voiceNeedsKey,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _editKey(LlmProviderType.groq),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.privacyNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
