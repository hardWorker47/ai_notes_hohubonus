import '../../core/errors.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/notes_local_datasource.dart';
import '../datasources/notes_remote_datasource.dart';
import '../models/note.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._remote, this._local);

  final NotesRemoteDataSource _remote;
  final NotesLocalDataSource _local;

  static const int maxAttempts = 3;

  @override
  Future<Note> generateSummary(String input) async {
    Object? lastError;
    StackTrace? lastStack;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final summary = await _remote.generateSummary(input);
        final note = Note(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          input: input,
          summary: summary,
          createdAt: DateTime.now(),
        );
        await _local.saveNote(note);
        return note;
      } on NetworkException catch (e, st) {
        lastError = e;
        lastStack = st;
        if (attempt < maxAttempts) {
          await Future.delayed(Duration(seconds: 1 << attempt));
        }
      } catch (e, st) {
        // Don't retry on API/Unknown errors — surface immediately
        Error.throwWithStackTrace(e, st);
      }
    }
    Error.throwWithStackTrace(lastError ?? Exception('Max retries exceeded'),
        lastStack ?? StackTrace.current);
  }

  @override
  Future<List<Note>> getHistory() => _local.getHistory();

  @override
  Future<void> clearHistory() => _local.clearHistory();
}
