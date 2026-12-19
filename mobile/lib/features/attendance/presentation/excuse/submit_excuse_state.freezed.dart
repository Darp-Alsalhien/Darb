// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'submit_excuse_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubmitExcuseState {

 bool get submitting; bool get success; String? get errorMessage;
/// Create a copy of SubmitExcuseState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitExcuseStateCopyWith<SubmitExcuseState> get copyWith => _$SubmitExcuseStateCopyWithImpl<SubmitExcuseState>(this as SubmitExcuseState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubmitExcuseState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitExcuseState&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as SubmitExcuseState;
  return Object.hash(runtimeType,_this.submitting,_this.success,_this.errorMessage);
}

@override
String toString() {
  final _this = this as SubmitExcuseState;
  return 'SubmitExcuseState(submitting: ${_this.submitting}, success: ${_this.success}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $SubmitExcuseStateCopyWith<$Res>  {
  factory $SubmitExcuseStateCopyWith(SubmitExcuseState value, $Res Function(SubmitExcuseState) _then) = _$SubmitExcuseStateCopyWithImpl;
@useResult
$Res call({
 bool submitting, bool success, String? errorMessage
});




}
/// @nodoc
class _$SubmitExcuseStateCopyWithImpl<$Res>
    implements $SubmitExcuseStateCopyWith<$Res> {
  _$SubmitExcuseStateCopyWithImpl(this._self, this._then);

  final SubmitExcuseState _self;
  final $Res Function(SubmitExcuseState) _then;

/// Create a copy of SubmitExcuseState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? submitting = null,Object? success = null,Object? errorMessage = freezed,}) {
  return _then(SubmitExcuseState(
submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmitExcuseState].
extension SubmitExcuseStatePatterns on SubmitExcuseState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmitExcuseState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmitExcuseState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmitExcuseState value)  $default,){
final _that = this;
switch (_that) {
case _SubmitExcuseState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmitExcuseState value)?  $default,){
final _that = this;
switch (_that) {
case _SubmitExcuseState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool submitting,  bool success,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmitExcuseState() when $default != null:
return $default(_that.submitting,_that.success,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool submitting,  bool success,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _SubmitExcuseState():
return $default(_that.submitting,_that.success,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool submitting,  bool success,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _SubmitExcuseState() when $default != null:
return $default(_that.submitting,_that.success,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _SubmitExcuseState implements SubmitExcuseState {
  const _SubmitExcuseState({this.submitting = false, this.success = false, this.errorMessage});
  

@override@JsonKey() final  bool submitting;
@override@JsonKey() final  bool success;
@override final  String? errorMessage;

/// Create a copy of SubmitExcuseState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmitExcuseStateCopyWith<_SubmitExcuseState> get copyWith => __$SubmitExcuseStateCopyWithImpl<_SubmitExcuseState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmitExcuseState&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.success, success) || other.success == success)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,submitting,success,errorMessage);
}

@override
String toString() {
    return 'SubmitExcuseState(submitting: $submitting, success: $success, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$SubmitExcuseStateCopyWith<$Res> implements $SubmitExcuseStateCopyWith<$Res> {
  factory _$SubmitExcuseStateCopyWith(_SubmitExcuseState value, $Res Function(_SubmitExcuseState) _then) = __$SubmitExcuseStateCopyWithImpl;
@override @useResult
$Res call({
 bool submitting, bool success, String? errorMessage
});




}
/// @nodoc
class __$SubmitExcuseStateCopyWithImpl<$Res>
    implements _$SubmitExcuseStateCopyWith<$Res> {
  __$SubmitExcuseStateCopyWithImpl(this._self, this._then);

  final _SubmitExcuseState _self;
  final $Res Function(_SubmitExcuseState) _then;

/// Create a copy of SubmitExcuseState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? submitting = null,Object? success = null,Object? errorMessage = freezed,}) {
  return _then(_SubmitExcuseState(
submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
