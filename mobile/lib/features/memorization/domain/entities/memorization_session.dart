import 'package:equatable/equatable.dart';

/// Mirrors web `RecitationGrade` / create schema enums.
enum RecitationGrade {
  excellent('EXCELLENT'),
  veryGood('VERY_GOOD'),
  good('GOOD'),
  acceptable('ACCEPTABLE'),
  poor('POOR');

  const RecitationGrade(this.apiValue);

  final String apiValue;

  static RecitationGrade? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final value in RecitationGrade.values) {
      if (value.apiValue == raw) return value;
    }
    return null;
  }
}

/// Body for POST `/api/v1/memorization` (web `MemorizationProgressCreateRequest`).
final class MemorizationCreateInput extends Equatable {
  const MemorizationCreateInput({
    required this.studentId,
    required this.circleId,
    required this.teacherId,
    required this.surahNumber,
    required this.ayahFrom,
    required this.ayahTo,
    required this.sessionDate,
    this.grade,
    this.tajweedScore,
    this.teacherNotes,
  });

  final String studentId;
  final String circleId;
  final String teacherId;
  final int surahNumber;
  final int ayahFrom;
  final int ayahTo;

  /// `YYYY-MM-DD`
  final String sessionDate;
  final RecitationGrade? grade;
  final int? tajweedScore;
  final String? teacherNotes;

  @override
  List<Object?> get props => [
        studentId,
        circleId,
        teacherId,
        surahNumber,
        ayahFrom,
        ayahTo,
        sessionDate,
        grade,
        tajweedScore,
        teacherNotes,
      ];
}

/// Body for PUT `/api/v1/memorization/{id}`.
final class MemorizationUpdateInput extends Equatable {
  const MemorizationUpdateInput({
    this.grade,
    this.tajweedScore,
    this.teacherNotes,
    this.audioUrl,
  });

  final RecitationGrade? grade;
  final int? tajweedScore;
  final String? teacherNotes;
  final String? audioUrl;

  @override
  List<Object?> get props => [grade, tajweedScore, teacherNotes, audioUrl];
}

final class MemorizationSession extends Equatable {
  const MemorizationSession({
    required this.id,
    required this.studentId,
    required this.circleId,
    required this.teacherId,
    required this.surahNumber,
    required this.ayahFrom,
    required this.ayahTo,
    required this.sessionDate,
    this.grade,
    this.tajweedScore,
    this.teacherNotes,
    this.selfReported = false,
    this.verified = false,
  });

  final String id;
  final String studentId;
  final String circleId;
  final String teacherId;
  final int surahNumber;
  final int ayahFrom;
  final int ayahTo;
  final String sessionDate;
  final RecitationGrade? grade;
  final int? tajweedScore;
  final String? teacherNotes;

  /// Logged by the student rather than by staff.
  final bool selfReported;

  /// A self-logged entry that staff have graded.
  final bool verified;

  @override
  List<Object?> get props => [
        id,
        studentId,
        circleId,
        teacherId,
        surahNumber,
        ayahFrom,
        ayahTo,
        sessionDate,
        grade,
        tajweedScore,
        teacherNotes,
        selfReported,
        verified,
      ];
}
