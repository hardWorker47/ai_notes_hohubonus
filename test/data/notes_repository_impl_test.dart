import 'package:ai_notes_hohubonus/core/errors.dart';
import 'package:ai_notes_hohubonus/data/datasources/notes_local_datasource.dart';
import 'package:ai_notes_hohubonus/data/datasources/notes_remote_datasource.dart';
import 'package:ai_notes_hohubonus/data/models/note.dart';
import 'package:ai_notes_hohubonus/data/repositories/notes_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements NotesRemoteDataSource {}

class _MockLocal extends Mock implements NotesLocalDataSource {}

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late NotesRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(Note(
      id: '0',
      input: '',
      summary: '',
      createdAt: DateTime.now(),
    ));
  });

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    repo = NotesRepositoryImpl(remote, local);
    when(() => local.saveNote(any())).thenAnswer((_) async {});
  });

  test('generateSummary — saves to local on success', () async {
    when(() => remote.generateSummary('Hi')).thenAnswer((_) async => 'Hello');

    final result = await repo.generateSummary('Hi');

    expect(result.input, 'Hi');
    expect(result.summary, 'Hello');
    verify(() => local.saveNote(any())).called(1);
  });

  test('generateSummary — surfaces ApiException without retry', () async {
    when(() => remote.generateSummary('Hi'))
        .thenThrow(const ApiException('boom'));

    await expectLater(repo.generateSummary('Hi'), throwsA(isA<ApiException>()));
    verify(() => remote.generateSummary('Hi')).called(1); // no retry
    verifyNever(() => local.saveNote(any()));
  });

  test('generateSummary — retries on NetworkException then surfaces', () async {
    when(() => remote.generateSummary('Hi'))
        .thenThrow(const NetworkException('offline'));

    await expectLater(
      repo.generateSummary('Hi'),
      throwsA(isA<NetworkException>()),
    );
    verify(() => remote.generateSummary('Hi'))
        .called(NotesRepositoryImpl.maxAttempts);
  }, timeout: const Timeout(Duration(seconds: 30)));
}
