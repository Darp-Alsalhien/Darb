// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'memorization_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MemorizationSessionDto {

 String get id; String get studentId; String get circleId; String get teacherId; int get surahNumber; int get ayahFrom; int get ayahTo; String get sessionDate; String? get grade; int? get tajweedScore; String? get teacherNotes; bool get selfReported; bool get verified;
/// Create a copy of MemorizationSessionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemorizationSessionDtoCopyWith<MemorizationSessionDto> get copyWith => _$MemorizationSessionDtoCopyWithImpl<MemorizationSessionDto>(this as MemorizationSessionDto, _$identity);

  /// Serializes this MemorizationSessionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MemorizationSessionDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MemorizationSessionDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.studentId, _this.studentId) || other.studentId == _this.studentId)&&(identical(other.circleId, _this.circleId) || other.circleId == _this.circleId)&&(identical(other.teacherId, _this.teacherId) || other.teacherId == _this.teacherId)&&(identical(other.surahNumber, _this.surahNumber) || other.surahNumber == _this.surahNumber)&&(identical(other.ayahFrom, _this.ayahFrom) || other.ayahFrom == _this.ayahFrom)&&(identical(other.ayahTo, _this.ayahTo) || other.ayahTo == _this.ayahTo)&&(identical(other.sessionDate, _this.sessionDate) || other.sessionDate == _this.sessionDate)&&(identical(other.grade, _this.grade) || other.grade == _this.grade)&&(identical(other.tajweedScore, _this.tajweedScore) || other.tajweedScore == _this.tajweedScore)&&(identical(other.teacherNotes, _this.teacherNotes) || other.teacherNotes == _this.teacherNotes)&&(identical(other.selfReported, _this.selfReported) || other.selfReported == _this.selfReported)&&(identical(other.verified, _this.verified) || other.verified == _this.verified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MemorizationSessionDto;
  return Object.hash(runtimeType,_this.id,_this.studentId,_this.circleId,_this.teacherId,_this.surahNumber,_this.ayahFrom,_this.ayahTo,_this.sessionDate,_this.grade,_this.tajweedScore,_this.teacherNotes,_this.selfReported,_this.verified);
}

@override
String toString() {
  final _this = this as MemorizationSessionDto;
  return 'MemorizationSessionDto(id: ${_this.id}, studentId: ${_this.studentId}, circleId: ${_this.circleId}, teacherId: ${_this.teacherId}, surahNumber: ${_this.surahNumber}, ayahFrom: ${_this.ayahFrom}, ayahTo: ${_this.ayahTo}, sessionDate: ${_this.sessionDate}, grade: ${_this.grade}, tajweedScore: ${_this.tajweedScore}, teacherNotes: ${_this.teacherNotes}, selfReported: ${_this.selfReported}, verified: ${_this.verified})';
}


}

/// @nodoc
abstract mixin class $MemorizationSessionDtoCopyWith<$Res>  {
  factory $MemorizationSessionDtoCopyWith(MemorizationSessionDto value, $Res Function(MemorizationSessionDto) _then) = _$MemorizationSessionDtoCopyWithImpl;
@useResult
$Res call({
 String id, String studentId, String circleId, String teacherId, int surahNumber, int ayahFrom, int ayahTo, String sessionDate, String? grade, int? tajweedScore, String? teacherNotes, bool selfReported, bool verified
});




}
/// @nodoc
class _$MemorizationSessionDtoCopyWithImpl<$Res>
    implements $MemorizationSessionDtoCopyWith<$Res> {
  _$MemorizationSessionDtoCopyWithImpl(this._self, this._then);

  final MemorizationSessionDto _self;
  final $Res Function(MemorizationSessionDto) _then;

/// Create a copy of MemorizationSessionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? studentId = null,Object? circleId = null,Object? teacherId = null,Object? surahNumber = null,Object? ayahFrom = null,Object? ayahTo = null,Object? sessionDate = null,Object? grade = freezed,Object? tajweedScore = freezed,Object? teacherNotes = freezed,Object? selfReported = null,Object? verified = null,}) {
  return _then(MemorizationSessionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,circleId: null == circleId ? _self.circleId : circleId // ignore: cast_nullable_to_non_nullable
as String,teacherId: null == teacherId ? _self.teacherId : teacherId // ignore: cast_nullable_to_non_nullable
as String,surahNumber: null == surahNumber ? _self.surahNumber : surahNumber // ignore: cast_nullable_to_non_nullable
as int,ayahFrom: null == ayahFrom ? _self.ayahFrom : ayahFrom // ignore: cast_nullable_to_non_nullable
as int,ayahTo: null == ayahTo ? _self.ayahTo : ayahTo // ignore: cast_nullable_to_non_nullable
as int,sessionDate: null == sessionDate ? _self.sessionDate : sessionDate // ignore: cast_nullable_to_non_nullable
as String,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as String?,tajweedScore: freezed == tajweedScore ? _self.tajweedScore : tajweedScore // ignore: cast_nullable_to_non_nullable
as int?,teacherNotes: freezed == teacherNotes ? _self.teacherNotes : teacherNotes // ignore: cast_nullable_to_non_nullable
as String?,selfReported: null == selfReported ? _self.selfReported : selfReported // ignore: cast_nullable_to_non_nullable
as bool,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MemorizationSessionDto].
extension MemorizationSessionDtoPatterns on MemorizationSessionDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MemorizationSessionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MemorizationSessionDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MemorizationSessionDto value)  $default,){
final _that = this;
switch (_that) {
case _MemorizationSessionDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MemorizationSessionDto value)?  $default,){
final _that = this;
switch (_that) {
case _MemorizationSessionDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String studentId,  String circleId,  String teacherId,  int surahNumber,  int ayahFrom,  int ayahTo,  String sessionDate,  String? grade,  int? tajweedScore,  String? teacherNotes,  bool selfReported,  bool verified)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MemorizationSessionDto() when $default != null:
return $default(_that.id,_that.studentId,_that.circleId,_that.teacherId,_that.surahNumber,_that.ayahFrom,_that.ayahTo,_that.sessionDate,_that.grade,_that.tajweedScore,_that.teacherNotes,_that.selfReported,_that.verified);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String studentId,  String circleId,  String teacherId,  int surahNumber,  int ayahFrom,  int ayahTo,  String sessionDate,  String? grade,  int? tajweedScore,  String? teacherNotes,  bool selfReported,  bool verified)  $default,) {final _that = this;
switch (_that) {
case _MemorizationSessionDto():
return $default(_that.id,_that.studentId,_that.circleId,_that.teacherId,_that.surahNumber,_that.ayahFrom,_that.ayahTo,_that.sessionDate,_that.grade,_that.tajweedScore,_that.teacherNotes,_that.selfReported,_that.verified);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String studentId,  String circleId,  String teacherId,  int surahNumber,  int ayahFrom,  int ayahTo,  String sessionDate,  String? grade,  int? tajweedScore,  String? teacherNotes,  bool selfReported,  bool verified)?  $default,) {final _that = this;
switch (_that) {
case _MemorizationSessionDto() when $default != null:
return $default(_that.id,_that.studentId,_that.circleId,_that.teacherId,_that.surahNumber,_that.ayahFrom,_that.ayahTo,_that.sessionDate,_that.grade,_that.tajweedScore,_that.teacherNotes,_that.selfReported,_that.verified);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MemorizationSessionDto extends MemorizationSessionDto {
  const _MemorizationSessionDto({required this.id, required this.studentId, required this.circleId, required this.teacherId, required this.surahNumber, required this.ayahFrom, required this.ayahTo, required this.sessionDate, this.grade, this.tajweedScore, this.teacherNotes, this.selfReported = false, this.verified = false}): super._();
  factory _MemorizationSessionDto.fromJson(Map<String, dynamic> json) => _$MemorizationSessionDtoFromJson(json);

@override final  String id;
@override final  String studentId;
@override final  String circleId;
@override final  String teacherId;
@override final  int surahNumber;
@override final  int ayahFrom;
@override final  int ayahTo;
@override final  String sessionDate;
@override final  String? grade;
@override final  int? tajweedScore;
@override final  String? teacherNotes;
@override@JsonKey() final  bool selfReported;
@override@JsonKey() final  bool verified;

/// Create a copy of MemorizationSessionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemorizationSessionDtoCopyWith<_MemorizationSessionDto> get copyWith => __$MemorizationSessionDtoCopyWithImpl<_MemorizationSessionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemorizationSessionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MemorizationSessionDto&&(identical(other.id, id) || other.id == id)&&(identical(other.studentId, studentId) || other.studentId == studentId)&&(identical(other.circleId, circleId) || other.circleId == circleId)&&(identical(other.teacherId, teacherId) || other.teacherId == teacherId)&&(identical(other.surahNumber, surahNumber) || other.surahNumber == surahNumber)&&(identical(other.ayahFrom, ayahFrom) || other.ayahFrom == ayahFrom)&&(identical(other.ayahTo, ayahTo) || other.ayahTo == ayahTo)&&(identical(other.sessionDate, sessionDate) || other.sessionDate == sessionDate)&&(identical(other.grade, grade) || other.grade == grade)&&(identical(other.tajweedScore, tajweedScore) || other.tajweedScore == tajweedScore)&&(identical(other.teacherNotes, teacherNotes) || other.teacherNotes == teacherNotes)&&(identical(other.selfReported, selfReported) || other.selfReported == selfReported)&&(identical(other.verified, verified) || other.verified == verified));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,studentId,circleId,teacherId,surahNumber,ayahFrom,ayahTo,sessionDate,grade,tajweedScore,teacherNotes,selfReported,verified);
}

@override
String toString() {
    return 'MemorizationSessionDto(id: $id, studentId: $studentId, circleId: $circleId, teacherId: $teacherId, surahNumber: $surahNumber, ayahFrom: $ayahFrom, ayahTo: $ayahTo, sessionDate: $sessionDate, grade: $grade, tajweedScore: $tajweedScore, teacherNotes: $teacherNotes, selfReported: $selfReported, verified: $verified)';
}


}

/// @nodoc
abstract mixin class _$MemorizationSessionDtoCopyWith<$Res> implements $MemorizationSessionDtoCopyWith<$Res> {
  factory _$MemorizationSessionDtoCopyWith(_MemorizationSessionDto value, $Res Function(_MemorizationSessionDto) _then) = __$MemorizationSessionDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String studentId, String circleId, String teacherId, int surahNumber, int ayahFrom, int ayahTo, String sessionDate, String? grade, int? tajweedScore, String? teacherNotes, bool selfReported, bool verified
});




}
/// @nodoc
class __$MemorizationSessionDtoCopyWithImpl<$Res>
    implements _$MemorizationSessionDtoCopyWith<$Res> {
  __$MemorizationSessionDtoCopyWithImpl(this._self, this._then);

  final _MemorizationSessionDto _self;
  final $Res Function(_MemorizationSessionDto) _then;

/// Create a copy of MemorizationSessionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? studentId = null,Object? circleId = null,Object? teacherId = null,Object? surahNumber = null,Object? ayahFrom = null,Object? ayahTo = null,Object? sessionDate = null,Object? grade = freezed,Object? tajweedScore = freezed,Object? teacherNotes = freezed,Object? selfReported = null,Object? verified = null,}) {
  return _then(_MemorizationSessionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,studentId: null == studentId ? _self.studentId : studentId // ignore: cast_nullable_to_non_nullable
as String,circleId: null == circleId ? _self.circleId : circleId // ignore: cast_nullable_to_non_nullable
as String,teacherId: null == teacherId ? _self.teacherId : teacherId // ignore: cast_nullable_to_non_nullable
as String,surahNumber: null == surahNumber ? _self.surahNumber : surahNumber // ignore: cast_nullable_to_non_nullable
as int,ayahFrom: null == ayahFrom ? _self.ayahFrom : ayahFrom // ignore: cast_nullable_to_non_nullable
as int,ayahTo: null == ayahTo ? _self.ayahTo : ayahTo // ignore: cast_nullable_to_non_nullable
as int,sessionDate: null == sessionDate ? _self.sessionDate : sessionDate // ignore: cast_nullable_to_non_nullable
as String,grade: freezed == grade ? _self.grade : grade // ignore: cast_nullable_to_non_nullable
as String?,tajweedScore: freezed == tajweedScore ? _self.tajweedScore : tajweedScore // ignore: cast_nullable_to_non_nullable
as int?,teacherNotes: freezed == teacherNotes ? _self.teacherNotes : teacherNotes // ignore: cast_nullable_to_non_nullable
as String?,selfReported: null == selfReported ? _self.selfReported : selfReported // ignore: cast_nullable_to_non_nullable
as bool,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
