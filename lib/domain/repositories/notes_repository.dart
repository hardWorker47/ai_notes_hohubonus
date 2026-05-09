import '../../data/models/note.dart';

abstract class NotesRepository {
  Future<Note> generateSummary(String input);
  Future<List<Note>> getHistory();
  Future<void> clearHistory();
}
