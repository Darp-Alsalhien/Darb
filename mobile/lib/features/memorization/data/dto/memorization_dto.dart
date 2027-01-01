import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/memorization_session.dart';

part 'memorization_dto.freezed.dart';
part 'memorization_dto.g.dart';

@freezed
abstract class MemorizationSessionDto with _$MemorizationSessionDto {
  const MemorizationSessionDto._();

  const factory MemorizationSessionDto({
    required String id,
    required String studentId,
    required String circleId,
    required String teacherId,
    required int surahNumber,
    required int ayahFrom,
    required int ayahTo,
    required String sessionDate,
    String? grade,
    int? tajweedScore,
    String? teacherNotes,
    @Default(false) bool selfReported,
    @Default(false) bool verified,
  }) = _MemorizationSessionDto;

  factory MemorizationSessionDto.fromJson(Map<String, dynamic> json) =>
      _$MemorizationSessionDtoFromJson(json);

  MemorizationSession toDomain() => MemorizationSession(
        id: id,
        studentId: studentId,
        circleId: circleId,
        teacherId: teacherId,
        surahNumber: surahNumber,
        ayahFrom: ayahFrom,
        ayahTo: ayahTo,
        sessionDate: sessionDate,
        grade: RecitationGrade.tryParse(grade),
        tajweedScore: tajweedScore,
        teacherNotes: teacherNotes,
        selfReported: selfReported,
        verified: verified,
      );
}

Map<String, dynamic> memorizationCreateBody(MemorizationCreateInput input) {
  final body = <String, dynamic>{
    'studentId': input.studentId,
    'circleId': input.circleId,
    'teacherId': input.teacherId,
    'surahNumber': input.surahNumber,
    'ayahFrom': input.ayahFrom,
    'ayahTo': input.ayahTo,
    'sessionDate': input.sessionDate,
    'grade': (input.grade ?? RecitationGrade.good).apiValue,
  };
  if (input.tajweedScore != null) {
    body['tajweedScore'] = input.tajweedScore;
  }
  if (input.teacherNotes != null && input.teacherNotes!.isNotEmpty) {
    body['teacherNotes'] = input.teacherNotes;
  }
  return body;
}

/// Body for POST `/api/v1/memorization/me`: students never send a grade.
Map<String, dynamic> memorizationSelfReportBody(MemorizationCreateInput input) {
  return memorizationCreateBody(input)
    ..remove('grade')
    ..remove('tajweedScore')
    ..remove('teacherNotes');
}

Map<String, dynamic> memorizationUpdateBody(MemorizationUpdateInput input) {
  final body = <String, dynamic>{};
  if (input.grade != null) {
    body['grade'] = input.grade!.apiValue;
  }
  if (input.tajweedScore != null) {
    body['tajweedScore'] = input.tajweedScore;
  }
  if (input.teacherNotes != null) {
    body['teacherNotes'] = input.teacherNotes;
  }
  if (input.audioUrl != null && input.audioUrl!.isNotEmpty) {
    body['audioUrl'] = input.audioUrl;
  }
  return body;
}
