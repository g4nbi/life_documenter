import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/memory.dart';
import '../services/hive_service.dart';

class MemoryNotifier extends StateNotifier<List<Memory>> {
  MemoryNotifier() : super([]) {
    _loadMemories();
  }

  void _loadMemories() {
    final box = HiveService.memoriesBox;
    final memories = box.values
        .map((jsonStr) {
          try {
            return Memory.fromJson(
                jsonDecode(jsonStr) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        })
        .whereType<Memory>()
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    state = memories;
  }

  Future<void> addMemory(Memory memory) async {
    await HiveService.memoriesBox.put(memory.id, jsonEncode(memory.toJson()));
    _loadMemories();
  }

  Future<void> updateMemory(Memory memory) async {
    await HiveService.memoriesBox.put(memory.id, jsonEncode(memory.toJson()));
    _loadMemories();
  }

  Future<void> deleteMemory(String id) async {
    await HiveService.memoriesBox.delete(id);
    _loadMemories();
  }

  Memory? getById(String id) {
    try {
      return state.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}

final memoryProvider =
    StateNotifierProvider<MemoryNotifier, List<Memory>>(
  (ref) => MemoryNotifier(),
);

final memoryByIdProvider = Provider.family<Memory?, String>((ref, id) {
  final memories = ref.watch(memoryProvider);
  try {
    return memories.firstWhere((m) => m.id == id);
  } catch (_) {
    return null;
  }
});
