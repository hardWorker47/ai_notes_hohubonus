import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/notes_local_datasource.dart';
import '../../data/datasources/notes_remote_datasource.dart';
import '../../data/models/note.dart';
import '../../data/repositories/notes_repository_impl.dart';
import '../../domain/repositories/notes_repository.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));
});

final notesRemoteDataSourceProvider = Provider<NotesRemoteDataSource>((ref) {
  return AnthropicRemoteDataSource(ref.watch(dioProvider));
});

final notesLocalDataSourceProvider = Provider<NotesLocalDataSource>((ref) {
  return HiveNotesLocalDataSource();
});

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepositoryImpl(
    ref.watch(notesRemoteDataSourceProvider),
    ref.watch(notesLocalDataSourceProvider),
  );
});

class NotesController extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    final repo = ref.watch(notesRepositoryProvider);
    return repo.getHistory();
  }

  Future<void> generateSummary(String input) async {
    if (input.trim().isEmpty) return;

    state = const AsyncLoading();
    try {
      final repo = ref.read(notesRepositoryProvider);
      await repo.generateSummary(input);
      state = AsyncData(await repo.getHistory());
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> clearHistory() async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(notesRepositoryProvider);
      await repo.clearHistory();
      state = const AsyncData(<Note>[]);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final notesControllerProvider =
    AsyncNotifierProvider<NotesController, List<Note>>(NotesController.new);
