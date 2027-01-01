// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memorization_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MemorizationSessionDto _$MemorizationSessionDtoFromJson(
  Map<String, dynamic> json,
) => _MemorizationSessionDto(
  id: json['id'] as String,
  studentId: json['studentId'] as String,
  circleId: json['circleId'] as String,
  teacherId: json['teacherId'] as String,
  surahNumber: (json['surahNumber'] as num).toInt(),
  ayahFrom: (json['ayahFrom'] as num).toInt(),
  ayahTo: (json['ayahTo'] as num).toInt(),
  sessionDate: json['sessionDate'] as String,
  grade: json['grade'] as String?,
  tajweedScore: (json['tajweedScore'] as num?)?.toInt(),
  teacherNotes: json['teacherNotes'] as String?,
  selfReported: json['selfReported'] as bool? ?? false,
  verified: json['verified'] as bool? ?? false,
);

Map<String, dynamic> _$MemorizationSessionDtoToJson(
  _MemorizationSessionDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'studentId': instance.studentId,
  'circleId': instance.circleId,
  'teacherId': instance.teacherId,
  'surahNumber': instance.surahNumber,
  'ayahFrom': instance.ayahFrom,
  'ayahTo': instance.ayahTo,
  'sessionDate': instance.sessionDate,
  'grade': instance.grade,
  'tajweedScore': instance.tajweedScore,
  'teacherNotes': instance.teacherNotes,
  'selfReported': instance.selfReported,
  'verified': instance.verified,
};
