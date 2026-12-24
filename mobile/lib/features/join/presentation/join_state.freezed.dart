// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JoinState {

 String get inviteCode; JoinRole get role; bool get submitting; bool get previewing; bool get success; String? get previewLabel; String? get errorMessage;
/// Create a copy of JoinState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinStateCopyWith<JoinState> get copyWith => _$JoinStateCopyWithImpl<JoinState>(this as JoinState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JoinState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinState&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.previewing, _this.previewing) || other.previewing == _this.previewing)&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.previewLabel, _this.previewLabel) || other.previewLabel == _this.previewLabel)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as JoinState;
  return Object.hash(runtimeType,_this.inviteCode,_this.role,_this.submitting,_this.previewing,_this.success,_this.previewLabel,_this.errorMessage);
}

@override
String toString() {
  final _this = this as JoinState;
  return 'JoinState(inviteCode: ${_this.inviteCode}, role: ${_this.role}, submitting: ${_this.submitting}, previewing: ${_this.previewing}, success: ${_this.success}, previewLabel: ${_this.previewLabel}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $JoinStateCopyWith<$Res>  {
  factory $JoinStateCopyWith(JoinState value, $Res Function(JoinState) _then) = _$JoinStateCopyWithImpl;
@useResult
$Res call({
 String inviteCode, JoinRole role, bool submitting, bool previewing, bool success, String? previewLabel, String? errorMessage
});




}
/// @nodoc
class _$JoinStateCopyWithImpl<$Res>
    implements $JoinStateCopyWith<$Res> {
  _$JoinStateCopyWithImpl(this._self, this._then);

  final JoinState _self;
  final $Res Function(JoinState) _then;

/// Create a copy of JoinState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inviteCode = null,Object? role = null,Object? submitting = null,Object? previewing = null,Object? success = null,Object? previewLabel = freezed,Object? errorMessage = freezed,}) {
  return _then(JoinState(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as JoinRole,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,previewing: null == previewing ? _self.previewing : previewing // ignore: cast_nullable_to_non_nullable
as bool,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,previewLabel: freezed == previewLabel ? _self.previewLabel : previewLabel // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinState].
extension JoinStatePatterns on JoinState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinState value)  $default,){
final _that = this;
switch (_that) {
case _JoinState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinState value)?  $default,){
final _that = this;
switch (_that) {
case _JoinState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String inviteCode,  JoinRole role,  bool submitting,  bool previewing,  bool success,  String? previewLabel,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinState() when $default != null:
return $default(_that.inviteCode,_that.role,_that.submitting,_that.previewing,_that.success,_that.previewLabel,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String inviteCode,  JoinRole role,  bool submitting,  bool previewing,  bool success,  String? previewLabel,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _JoinState():
return $default(_that.inviteCode,_that.role,_that.submitting,_that.previewing,_that.success,_that.previewLabel,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String inviteCode,  JoinRole role,  bool submitting,  bool previewing,  bool success,  String? previewLabel,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _JoinState() when $default != null:
return $default(_that.inviteCode,_that.role,_that.submitting,_that.previewing,_that.success,_that.previewLabel,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _JoinState implements JoinState {
  const _JoinState({this.inviteCode = '', this.role = JoinRole.student, this.submitting = false, this.previewing = false, this.success = false, this.previewLabel, this.errorMessage});
  

@override@JsonKey() final  String inviteCode;
@override@JsonKey() final  JoinRole role;
@override@JsonKey() final  bool submitting;
@override@JsonKey() final  bool previewing;
@override@JsonKey() final  bool success;
@override final  String? previewLabel;
@override final  String? errorMessage;

/// Create a copy of JoinState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinStateCopyWith<_JoinState> get copyWith => __$JoinStateCopyWithImpl<_JoinState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinState&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.role, role) || other.role == role)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.previewing, previewing) || other.previewing == previewing)&&(identical(other.success, success) || other.success == success)&&(identical(other.previewLabel, previewLabel) || other.previewLabel == previewLabel)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,inviteCode,role,submitting,previewing,success,previewLabel,errorMessage);
}

@override
String toString() {
    return 'JoinState(inviteCode: $inviteCode, role: $role, submitting: $submitting, previewing: $previewing, success: $success, previewLabel: $previewLabel, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$JoinStateCopyWith<$Res> implements $JoinStateCopyWith<$Res> {
  factory _$JoinStateCopyWith(_JoinState value, $Res Function(_JoinState) _then) = __$JoinStateCopyWithImpl;
@override @useResult
$Res call({
 String inviteCode, JoinRole role, bool submitting, bool previewing, bool success, String? previewLabel, String? errorMessage
});




}
/// @nodoc
class __$JoinStateCopyWithImpl<$Res>
    implements _$JoinStateCopyWith<$Res> {
  __$JoinStateCopyWithImpl(this._self, this._then);

  final _JoinState _self;
  final $Res Function(_JoinState) _then;

/// Create a copy of JoinState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inviteCode = null,Object? role = null,Object? submitting = null,Object? previewing = null,Object? success = null,Object? previewLabel = freezed,Object? errorMessage = freezed,}) {
  return _then(_JoinState(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as JoinRole,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,previewing: null == previewing ? _self.previewing : previewing // ignore: cast_nullable_to_non_nullable
as bool,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,previewLabel: freezed == previewLabel ? _self.previewLabel : previewLabel // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
