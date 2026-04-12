import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:focusflow/app/di/injection.dart';
import 'package:focusflow/features/agent_chat/data/datasources/chat_api_service.dart';
import 'package:focusflow/features/agent_chat/data/datasources/providers/llm_provider.dart';

/// Full-screen settings page for selecting the LLM provider, model, and
/// managing API keys.
class LlmSettingsPage extends StatefulWidget {
  const LlmSettingsPage({super.key});

  @override
  State<LlmSettingsPage> createState() => _LlmSettingsPageState();
}

class _LlmSettingsPageState extends State<LlmSettingsPage> {
  late final ChatApiService _service = getIt<ChatApiService>();
  late final FlutterSecureStorage _secureStorage =
      getIt<FlutterSecureStorage>();
  late LlmProviderType _selectedProvider = _service.selectedProviderType;
  late String _selectedModel = _service.selectedModel;
  final Map<LlmProviderType, bool> _hasKey = {};
  bool _hasGroqKey = false;

  @override
  void initState() {
    super.initState();
    _loadKeyStatus();
  }

  Future<void> _loadKeyStatus() async {
    for (final type in LlmProviderType.values) {
      _hasKey[type] = await _service.hasApiKey(type);
    }
    final groqKey = await _secureStorage.read(key: 'groq_api_key');
    _hasGroqKey = groqKey != null && groqKey.isNotEmpty;
    if (mounted) setState(() {});
  }

  Future<void> _selectProvider(LlmProviderType type) async {
    await _service.setProvider(type);
    setState(() {
      _selectedProvider = type;
      _selectedModel = llmProviderConfigs[type]!.defaultModel;
    });
  }

  Future<void> _selectModel(String model) async {
    await _service.setModel(model);
    setState(() => _selectedModel = model);
  }

  Future<void> _showApiKeyDialog(LlmProviderType type) async {
    final config = llmProviderConfigs[type]!;
    final controller = TextEditingController();
    final existingKey = await _service.getApiKey(type);
    if (existingKey != null && existingKey.isNotEmpty) {
      controller.text = existingKey;
    }

    if (!mounted) return;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${config.displayName} API Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enter your ${config.displayName} API key.'),
            if (config.apiKeyUrl != null) ...[
              const Gap(8),
              GestureDetector(
                onTap: () => launchUrl(Uri.parse(config.apiKeyUrl!)),
                child: Text(
                  'Get your API key from ${config.displayName} →',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
            const Gap(16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: _hintForProvider(type),
                labelText: 'API Key',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _service.saveApiKey(type, '');
              if (context.mounted) Navigator.pop(context, '');
            },
            child: Text(
              'Remove',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result != null) {
      if (result.isNotEmpty) {
        await _service.saveApiKey(type, result);
      }
      _hasKey[type] = result.isNotEmpty;
      if (mounted) setState(() {});
    }
  }

  String _hintForProvider(LlmProviderType type) {
    return switch (type) {
      LlmProviderType.anthropic => 'sk-ant-...',
      LlmProviderType.openai => 'sk-...',
      LlmProviderType.google => 'AIza...',
      LlmProviderType.mistral => 'API key',
      LlmProviderType.openRouter => 'sk-or-...',
      LlmProviderType.groq => 'gsk_...',
      LlmProviderType.ollama => 'Not required',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('LLM Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Provider selection
          Text('Provider', style: theme.textTheme.titleMedium),
          const Gap(8),
          ...LlmProviderType.values.map((type) {
            final config = llmProviderConfigs[type]!;
            final isSelected = type == _selectedProvider;
            final hasKey = _hasKey[type] ?? false;
            final needsKey = config.requiresApiKey;

            return Card(
              elevation: isSelected ? 2 : 0,
              color: isSelected
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerHighest,
              child: ListTile(
                leading: Icon(
                  _iconForProvider(type),
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                title: Text(config.displayName),
                subtitle: Text(
                  needsKey
                      ? (hasKey ? 'API key configured' : 'No API key')
                      : 'No key needed',
                  style: TextStyle(
                    color: needsKey && !hasKey
                        ? colorScheme.error
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (needsKey)
                      IconButton(
                        icon: Icon(
                          hasKey ? Icons.key : Icons.key_off,
                          size: 20,
                        ),
                        onPressed: () => _showApiKeyDialog(type),
                        tooltip: 'Manage API key',
                      ),
                    if (isSelected)
                      Icon(Icons.check_circle, color: colorScheme.primary),
                  ],
                ),
                onTap: () => _selectProvider(type),
              ),
            );
          }),

          const Gap(24),

          // Model selection
          Text('Model', style: theme.textTheme.titleMedium),
          const Gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: llmProviderConfigs[_selectedProvider]!
                .availableModels
                .map((model) {
              final isSelected = model == _selectedModel;
              return ChoiceChip(
                label: Text(model),
                selected: isSelected,
                onSelected: (_) => _selectModel(model),
              );
            }).toList(),
          ),

          const Gap(24),

          // Current config summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current Configuration',
                      style: theme.textTheme.titleSmall),
                  const Gap(8),
                  _ConfigRow(
                    label: 'Provider',
                    value:
                        llmProviderConfigs[_selectedProvider]!.displayName,
                  ),
                  _ConfigRow(label: 'Model', value: _selectedModel),
                  _ConfigRow(
                    label: 'API Key',
                    value: (_hasKey[_selectedProvider] ?? false)
                        ? 'Configured'
                        : (llmProviderConfigs[_selectedProvider]!
                                .requiresApiKey
                            ? 'Missing'
                            : 'Not required'),
                  ),
                ],
              ),
            ),
          ),

          const Gap(24),

          // Voice input (Groq Whisper)
          Text('Voice Input', style: theme.textTheme.titleMedium),
          const Gap(8),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.mic,
                color: _hasGroqKey
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              title: const Text('Groq Whisper (Free)'),
              subtitle: Text(
                _hasGroqKey
                    ? 'API key configured — voice input enabled'
                    : 'Add a free Groq API key to enable voice input',
                style: TextStyle(
                  color: _hasGroqKey
                      ? colorScheme.onSurfaceVariant
                      : colorScheme.error,
                ),
              ),
              trailing: IconButton(
                icon: Icon(
                  _hasGroqKey ? Icons.key : Icons.key_off,
                  size: 20,
                ),
                onPressed: _showGroqKeyDialog,
                tooltip: 'Manage Groq API key',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showGroqKeyDialog() async {
    final controller = TextEditingController();
    final existingKey =
        await _secureStorage.read(key: 'groq_api_key');
    if (existingKey != null && existingKey.isNotEmpty) {
      controller.text = existingKey;
    }

    if (!mounted) return;

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Groq API Key (Free)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Groq provides free Whisper speech-to-text. '
              'Get a free API key:',
            ),
            const Gap(8),
            GestureDetector(
              onTap: () =>
                  launchUrl(Uri.parse('https://console.groq.com/keys')),
              child: Text(
                'console.groq.com/keys →',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const Gap(16),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'gsk_...',
                labelText: 'API Key',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _secureStorage.write(
                  key: 'groq_api_key', value: '');
              if (context.mounted) Navigator.pop(context, '');
            },
            child: Text(
              'Remove',
              style:
                  TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result != null) {
      if (result.isNotEmpty) {
        await _secureStorage.write(
            key: 'groq_api_key', value: result);
      }
      _hasGroqKey = result.isNotEmpty;
      if (mounted) setState(() {});
    }
  }

  IconData _iconForProvider(LlmProviderType type) {
    return switch (type) {
      LlmProviderType.anthropic => Icons.auto_awesome,
      LlmProviderType.openai => Icons.psychology,
      LlmProviderType.google => Icons.cloud,
      LlmProviderType.mistral => Icons.air,
      LlmProviderType.openRouter => Icons.route,
      LlmProviderType.groq => Icons.bolt,
      LlmProviderType.ollama => Icons.computer,
    };
  }
}

class _ConfigRow extends StatelessWidget {
  const _ConfigRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
