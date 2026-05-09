import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'note.freezed.dart';
part 'note.g.dart';

@freezed
class Note with _$Note {
  @HiveType(typeId: 0, adapterName: 'NoteAdapter')
  const factory Note({
    @HiveField(0) required String id,
    @HiveField(1) required String input,
    @HiveField(2) required String summary,
    @HiveField(3) required DateTime createdAt,
  }) = _Note;

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);
}
