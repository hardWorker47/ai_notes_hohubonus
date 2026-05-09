import 'package:hive/hive.dart';

import '../models/note.dart';

abstract class NotesLocalDataSource {
  Future<List<Note>> getHistory();
  Future<void> saveNote(Note note);
  Future<void> clearHistory();
}

class HiveNotesLocalDataSource implements NotesLocalDataSource {
  static const String boxName = 'notes';
  static const int maxHistorySize = 20;

  Future<Box<Note>> _openBox() async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<Note>(boxName);
    }
    return Hive.openBox<Note>(boxName);
  }

  @override
  Future<List<Note>> getHistory() async {
    final box = await _openBox();
    final items = box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items.take(maxHistorySize).toList(growable: false);
  }

  @override
  Future<void> saveNote(Note note) async {
    final box = await _openBox();
    await box.put(note.id, note);

    // Trim to last `maxHistorySize` to keep storage bounded
    if (box.length > maxHistorySize) {
      final all = box.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final toDelete = all.skip(maxHistorySize).map((n) => n.id);
      await box.deleteAll(toDelete);
    }
  }

  @override
  Future<void> clearHistory() async {
    final box = await _openBox();
    await box.clear();
  }
}
