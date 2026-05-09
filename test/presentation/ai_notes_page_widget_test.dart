import 'package:ai_notes_hohubonus/data/models/note.dart';
import 'package:ai_notes_hohubonus/domain/repositories/notes_repository.dart';
import 'package:ai_notes_hohubonus/presentation/controllers/notes_controller.dart';
import 'package:ai_notes_hohubonus/presentation/pages/ai_notes_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late _MockNotesRepository repo;

  setUp(() {
    repo = _MockNotesRepository();
    when(() => repo.getHistory()).thenAnswer((_) async => <Note>[]);
  });

  testWidgets('Generate flow — shows summary in history', (tester) async {
    final note = Note(
      id: '1',
      input: 'Test input',
      summary: 'Mocked summary',
      createdAt: DateTime.now(),
    );
    when(() => repo.generateSummary(any())).thenAnswer((_) async => note);

    await tester.pumpWidget(ProviderScope(
      overrides: [notesRepositoryProvider.overrideWithValue(repo)],
      child: const MaterialApp(home: AiNotesPage()),
    ));
    await tester.pumpAndSettle();

    // Empty state
    expect(find.text('No summaries yet'), findsOneWidget);

    // Type and tap
    await tester.enterText(find.byType(TextField), 'Test input');
    when(() => repo.getHistory()).thenAnswer((_) async => [note]);

    await tester.tap(find.text('Generate Summary'));
    await tester.pumpAndSettle();

    expect(find.text('Mocked summary'), findsOneWidget);
  });
}
