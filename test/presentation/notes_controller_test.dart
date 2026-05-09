import 'package:ai_notes_hohubonus/data/models/note.dart';
import 'package:ai_notes_hohubonus/domain/repositories/notes_repository.dart';
import 'package:ai_notes_hohubonus/presentation/controllers/notes_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockNotesRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = _MockNotesRepository();
    when(() => repo.getHistory()).thenAnswer((_) async => <Note>[]);
    container = ProviderContainer(overrides: [
      notesRepositoryProvider.overrideWithValue(repo),
    ]);
  });

  tearDown(() => container.dispose());

  test('initial state — empty history (data)', () async {
    final notes = await container.read(notesControllerProvider.future);
    expect(notes, isEmpty);
  });

  test('generateSummary — happy path → AsyncData with note', () async {
    final note = Note(
      id: '1',
      input: 'Hello world',
      summary: 'Greeting',
      createdAt: DateTime.now(),
    );
    when(() => repo.generateSummary(any())).thenAnswer((_) async => note);
    when(() => repo.getHistory()).thenAnswer((_) async => [note]);

    await container
        .read(notesControllerProvider.notifier)
        .generateSummary('Hello world');

    final state = container.read(notesControllerProvider);
    expect(state, isA<AsyncData<List<Note>>>());
    expect(state.value!.length, 1);
    expect(state.value!.first.summary, 'Greeting');
  });

  test('generateSummary — error → AsyncError', () async {
    when(() => repo.getHistory()).thenAnswer((_) async => <Note>[]);
    when(() => repo.generateSummary(any())).thenThrow(Exception('Network'));

    // Drain initial state first
    await container.read(notesControllerProvider.future);

    await container
        .read(notesControllerProvider.notifier)
        .generateSummary('Hello');

    final state = container.read(notesControllerProvider);
    expect(state, isA<AsyncError>());
  });

  test('generateSummary — empty/whitespace input → no-op', () async {
    await container.read(notesControllerProvider.future);
    await container.read(notesControllerProvider.notifier).generateSummary('   ');
    verifyNever(() => repo.generateSummary(any()));
  });
}
