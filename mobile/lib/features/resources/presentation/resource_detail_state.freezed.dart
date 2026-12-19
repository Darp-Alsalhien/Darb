// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resource_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ResourceDetailState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResourceDetailState()';
}


}

/// @nodoc
class $ResourceDetailStateCopyWith<$Res>  {
$ResourceDetailStateCopyWith(ResourceDetailState _, $Res Function(ResourceDetailState) __);
}


/// Adds pattern-matching-related methods to [ResourceDetailState].
extension ResourceDetailStatePatterns on ResourceDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ResourceDetailLoading value)?  loading,TResult Function( ResourceDetailReady value)?  ready,TResult Function( ResourceDetailError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ResourceDetailLoading() when loading != null:
return loading(_that);case ResourceDetailReady() when ready != null:
return ready(_that);case ResourceDetailError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ResourceDetailLoading value)  loading,required TResult Function( ResourceDetailReady value)  ready,required TResult Function( ResourceDetailError value)  error,}){
final _that = this;
switch (_that) {
case ResourceDetailLoading():
return loading(_that);case ResourceDetailReady():
return ready(_that);case ResourceDetailError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ResourceDetailLoading value)?  loading,TResult? Function( ResourceDetailReady value)?  ready,TResult? Function( ResourceDetailError value)?  error,}){
final _that = this;
switch (_that) {
case ResourceDetailLoading() when loading != null:
return loading(_that);case ResourceDetailReady() when ready != null:
return ready(_that);case ResourceDetailError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( CatalogItem item)?  ready,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ResourceDetailLoading() when loading != null:
return loading();case ResourceDetailReady() when ready != null:
return ready(_that.item);case ResourceDetailError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( CatalogItem item)  ready,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case ResourceDetailLoading():
return loading();case ResourceDetailReady():
return ready(_that.item);case ResourceDetailError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( CatalogItem item)?  ready,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case ResourceDetailLoading() when loading != null:
return loading();case ResourceDetailReady() when ready != null:
return ready(_that.item);case ResourceDetailError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ResourceDetailLoading implements ResourceDetailState {
  const ResourceDetailLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResourceDetailState.loading()';
}


}




/// @nodoc


class ResourceDetailReady implements ResourceDetailState {
  const ResourceDetailReady(this.item);
  

 final  CatalogItem item;

/// Create a copy of ResourceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResourceDetailReadyCopyWith<ResourceDetailReady> get copyWith => _$ResourceDetailReadyCopyWithImpl<ResourceDetailReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceDetailReady&&(identical(other.item, item) || other.item == item));
}


@override
int get hashCode {
    return Object.hash(runtimeType,item);
}

@override
String toString() {
    return 'ResourceDetailState.ready(item: $item)';
}


}

/// @nodoc
abstract mixin class $ResourceDetailReadyCopyWith<$Res> implements $ResourceDetailStateCopyWith<$Res> {
  factory $ResourceDetailReadyCopyWith(ResourceDetailReady value, $Res Function(ResourceDetailReady) _then) = _$ResourceDetailReadyCopyWithImpl;
@useResult
$Res call({
 CatalogItem item
});




}
/// @nodoc
class _$ResourceDetailReadyCopyWithImpl<$Res>
    implements $ResourceDetailReadyCopyWith<$Res> {
  _$ResourceDetailReadyCopyWithImpl(this._self, this._then);

  final ResourceDetailReady _self;
  final $Res Function(ResourceDetailReady) _then;

/// Create a copy of ResourceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? item = null,}) {
  return _then(ResourceDetailReady(
null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as CatalogItem,
  ));
}


}

/// @nodoc


class ResourceDetailError implements ResourceDetailState {
  const ResourceDetailError(this.message);
  

 final  String message;

/// Create a copy of ResourceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResourceDetailErrorCopyWith<ResourceDetailError> get copyWith => _$ResourceDetailErrorCopyWithImpl<ResourceDetailError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceDetailError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ResourceDetailState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $ResourceDetailErrorCopyWith<$Res> implements $ResourceDetailStateCopyWith<$Res> {
  factory $ResourceDetailErrorCopyWith(ResourceDetailError value, $Res Function(ResourceDetailError) _then) = _$ResourceDetailErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ResourceDetailErrorCopyWithImpl<$Res>
    implements $ResourceDetailErrorCopyWith<$Res> {
  _$ResourceDetailErrorCopyWithImpl(this._self, this._then);

  final ResourceDetailError _self;
  final $Res Function(ResourceDetailError) _then;

/// Create a copy of ResourceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ResourceDetailError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
