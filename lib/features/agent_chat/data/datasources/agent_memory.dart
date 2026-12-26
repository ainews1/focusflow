import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// A durable fact about how the user works.
class MemoryFact {
  const MemoryFact({required this.id, required this.text});

  final String id;
  final String text;
}

/// Small on-device store of facts the agent should remember between chats.
class AgentMemory {
  AgentMemory(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'agent_memory';
  static const maxFacts = 60;

  List<MemoryFact> get facts {
    final raw = _prefs.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final item in jsonDecode(raw) as List)
          MemoryFact(
            id: (item as Map)['id'] as String,
            text: item['text'] as String,
          ),
      ];
    } on FormatException {
      return [];
    }
  }

  /// Saves [text], returning the existing fact if it is already known.
  Future<MemoryFact> add(String text) async {
    final trimmed = text.trim();
    final current = facts;
    for (final fact in current) {
      if (fact.text.toLowerCase() == trimmed.toLowerCase()) return fact;
    }
    final fact = MemoryFact(
      id: const Uuid().v4().substring(0, 8),
      text: trimmed,
    );
    current.add(fact);
    if (current.length > maxFacts) current.removeAt(0);
    await _save(current);
    return fact;
  }

  Future<bool> remove(String id) async {
    final current = facts;
    final before = current.length;
    current.removeWhere((f) => f.id == id);
    await _save(current);
    return current.length != before;
  }

  Future<void> clear() => _prefs.remove(_key);

  Future<void> _save(List<MemoryFact> list) => _prefs.setString(
        _key,
        jsonEncode([
          for (final f in list) {'id': f.id, 'text': f.text},
        ]),
      );
}
