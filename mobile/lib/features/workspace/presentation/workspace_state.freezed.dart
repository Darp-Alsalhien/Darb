// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workspace_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkspaceState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WorkspaceState()';
}


}

/// @nodoc
class $WorkspaceStateCopyWith<$Res>  {
$WorkspaceStateCopyWith(WorkspaceState _, $Res Function(WorkspaceState) __);
}


/// Adds pattern-matching-related methods to [WorkspaceState].
extension WorkspaceStatePatterns on WorkspaceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WorkspaceLoading value)?  loading,TResult Function( WorkspaceReady value)?  ready,TResult Function( WorkspaceError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WorkspaceLoading() when loading != null:
return loading(_that);case WorkspaceReady() when ready != null:
return ready(_that);case WorkspaceError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WorkspaceLoading value)  loading,required TResult Function( WorkspaceReady value)  ready,required TResult Function( WorkspaceError value)  error,}){
final _that = this;
switch (_that) {
case WorkspaceLoading():
return loading(_that);case WorkspaceReady():
return ready(_that);case WorkspaceError():
return error(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WorkspaceLoading value)?  loading,TResult? Function( WorkspaceReady value)?  ready,TResult? Function( WorkspaceError value)?  error,}){
final _that = this;
switch (_that) {
case WorkspaceLoading() when loading != null:
return loading(_that);case WorkspaceReady() when ready != null:
return ready(_that);case WorkspaceError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( WorkspaceProfile? profile)?  ready,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WorkspaceLoading() when loading != null:
return loading();case WorkspaceReady() when ready != null:
return ready(_that.profile);case WorkspaceError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( WorkspaceProfile? profile)  ready,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case WorkspaceLoading():
return loading();case WorkspaceReady():
return ready(_that.profile);case WorkspaceError():
return error(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( WorkspaceProfile? profile)?  ready,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case WorkspaceLoading() when loading != null:
return loading();case WorkspaceReady() when ready != null:
return ready(_that.profile);case WorkspaceError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class WorkspaceLoading implements WorkspaceState {
  const WorkspaceLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WorkspaceState.loading()';
}


}




/// @nodoc


class WorkspaceReady implements WorkspaceState {
  const WorkspaceReady(this.profile);
  

 final  WorkspaceProfile? profile;

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkspaceReadyCopyWith<WorkspaceReady> get copyWith => _$WorkspaceReadyCopyWithImpl<WorkspaceReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceReady&&(identical(other.profile, profile) || other.profile == profile));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profile);
}

@override
String toString() {
    return 'WorkspaceState.ready(profile: $profile)';
}


}

/// @nodoc
abstract mixin class $WorkspaceReadyCopyWith<$Res> implements $WorkspaceStateCopyWith<$Res> {
  factory $WorkspaceReadyCopyWith(WorkspaceReady value, $Res Function(WorkspaceReady) _then) = _$WorkspaceReadyCopyWithImpl;
@useResult
$Res call({
 WorkspaceProfile? profile
});




}
/// @nodoc
class _$WorkspaceReadyCopyWithImpl<$Res>
    implements $WorkspaceReadyCopyWith<$Res> {
  _$WorkspaceReadyCopyWithImpl(this._self, this._then);

  final WorkspaceReady _self;
  final $Res Function(WorkspaceReady) _then;

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? profile = freezed,}) {
  return _then(WorkspaceReady(
freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as WorkspaceProfile?,
  ));
}


}

/// @nodoc


class WorkspaceError implements WorkspaceState {
  const WorkspaceError(this.message);
  

 final  String message;

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkspaceErrorCopyWith<WorkspaceError> get copyWith => _$WorkspaceErrorCopyWithImpl<WorkspaceError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'WorkspaceState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $WorkspaceErrorCopyWith<$Res> implements $WorkspaceStateCopyWith<$Res> {
  factory $WorkspaceErrorCopyWith(WorkspaceError value, $Res Function(WorkspaceError) _then) = _$WorkspaceErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$WorkspaceErrorCopyWithImpl<$Res>
    implements $WorkspaceErrorCopyWith<$Res> {
  _$WorkspaceErrorCopyWithImpl(this._self, this._then);

  final WorkspaceError _self;
  final $Res Function(WorkspaceError) _then;

/// Create a copy of WorkspaceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(WorkspaceError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
