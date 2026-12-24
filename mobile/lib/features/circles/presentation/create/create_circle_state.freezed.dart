// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_circle_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreateCircleState {

 bool get submitting; bool get success; String? get errorMessage;
/// Create a copy of CreateCircleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateCircleStateCopyWith<CreateCircleState> get copyWith => _$CreateCircleStateCopyWithImpl<CreateCircleState>(this as CreateCircleState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CreateCircleState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateCircleState&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as CreateCircleState;
  return Object.hash(runtimeType,_this.submitting,_this.success,_this.errorMessage);
}

@override
String toString() {
  final _this = this as CreateCircleState;
  return 'CreateCircleState(submitting: ${_this.submitting}, success: ${_this.success}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $CreateCircleStateCopyWith<$Res>  {
  factory $CreateCircleStateCopyWith(CreateCircleState value, $Res Function(CreateCircleState) _then) = _$CreateCircleStateCopyWithImpl;
@useResult
$Res call({
 bool submitting, bool success, String? errorMessage
});




}
/// @nodoc
class _$CreateCircleStateCopyWithImpl<$Res>
    implements $CreateCircleStateCopyWith<$Res> {
  _$CreateCircleStateCopyWithImpl(this._self, this._then);

  final CreateCircleState _self;
  final $Res Function(CreateCircleState) _then;

/// Create a copy of CreateCircleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? submitting = null,Object? success = null,Object? errorMessage = freezed,}) {
  return _then(CreateCircleState(
submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateCircleState].
extension CreateCircleStatePatterns on CreateCircleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateCircleState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateCircleState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateCircleState value)  $default,){
final _that = this;
switch (_that) {
case _CreateCircleState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateCircleState value)?  $default,){
final _that = this;
switch (_that) {
case _CreateCircleState() when $default != null:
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
case _CreateCircleState() when $default != null:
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
case _CreateCircleState():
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
case _CreateCircleState() when $default != null:
return $default(_that.submitting,_that.success,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _CreateCircleState implements CreateCircleState {
  const _CreateCircleState({this.submitting = false, this.success = false, this.errorMessage});
  

@override@JsonKey() final  bool submitting;
@override@JsonKey() final  bool success;
@override final  String? errorMessage;

/// Create a copy of CreateCircleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateCircleStateCopyWith<_CreateCircleState> get copyWith => __$CreateCircleStateCopyWithImpl<_CreateCircleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateCircleState&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.success, success) || other.success == success)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,submitting,success,errorMessage);
}

@override
String toString() {
    return 'CreateCircleState(submitting: $submitting, success: $success, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$CreateCircleStateCopyWith<$Res> implements $CreateCircleStateCopyWith<$Res> {
  factory _$CreateCircleStateCopyWith(_CreateCircleState value, $Res Function(_CreateCircleState) _then) = __$CreateCircleStateCopyWithImpl;
@override @useResult
$Res call({
 bool submitting, bool success, String? errorMessage
});




}
/// @nodoc
class __$CreateCircleStateCopyWithImpl<$Res>
    implements _$CreateCircleStateCopyWith<$Res> {
  __$CreateCircleStateCopyWithImpl(this._self, this._then);

  final _CreateCircleState _self;
  final $Res Function(_CreateCircleState) _then;

/// Create a copy of CreateCircleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? submitting = null,Object? success = null,Object? errorMessage = freezed,}) {
  return _then(_CreateCircleState(
submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
