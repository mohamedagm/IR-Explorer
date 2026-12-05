import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:ir_explorer/core/ir/corpus.dart';

class CorpusManager {
  static final CorpusManager instance = CorpusManager._internal();
  CorpusManager._internal();

  static const String _boxName = 'corpus_box';
  late Box<String> _box;

  final ValueNotifier<Map<int, String>> corpusNotifier = ValueNotifier({});

  Future<void> init() async {
    _box = await Hive.openBox<String>(_boxName);

    if (_box.isEmpty) {
      // Load initial hardcoded data if box is empty
      for (var entry in initialCorpus.entries) {
        await _box.put(entry.key, entry.value);
      }
    }

    _updateNotifier();
  }

  Map<int, String> get corpus => corpusNotifier.value;

  void _updateNotifier() {
    final Map<int, String> data = {};
    for (var key in _box.keys) {
      data[key as int] = _box.get(key)!;
    }
    corpusNotifier.value = Map.unmodifiable(data);
  }

  Future<void> addDocument(String content) async {
    int nextId = 1;
    if (_box.isNotEmpty) {
      nextId = (_box.keys.cast<int>().reduce((a, b) => a > b ? a : b)) + 1;
    }
    await _box.put(nextId, content);
    _updateNotifier();
  }

  Future<void> removeDocument(int id) async {
    await _box.delete(id);
    _updateNotifier();
  }

  Future<void> resetToDefault() async {
    await _box.clear();
    for (var entry in initialCorpus.entries) {
      await _box.put(entry.key, entry.value);
    }
    _updateNotifier();
  }
}
