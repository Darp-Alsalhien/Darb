// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resource_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ResourceListState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceListState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResourceListState()';
}


}

/// @nodoc
class $ResourceListStateCopyWith<$Res>  {
$ResourceListStateCopyWith(ResourceListState _, $Res Function(ResourceListState) __);
}


/// Adds pattern-matching-related methods to [ResourceListState].
extension ResourceListStatePatterns on ResourceListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ResourceListLoading value)?  loading,TResult Function( ResourceListReady value)?  ready,TResult Function( ResourceListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ResourceListLoading() when loading != null:
return loading(_that);case ResourceListReady() when ready != null:
return ready(_that);case ResourceListError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ResourceListLoading value)  loading,required TResult Function( ResourceListReady value)  ready,required TResult Function( ResourceListError value)  error,}){
final _that = this;
switch (_that) {
case ResourceListLoading():
return loading(_that);case ResourceListReady():
return ready(_that);case ResourceListError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ResourceListLoading value)?  loading,TResult? Function( ResourceListReady value)?  ready,TResult? Function( ResourceListError value)?  error,}){
final _that = this;
switch (_that) {
case ResourceListLoading() when loading != null:
return loading(_that);case ResourceListReady() when ready != null:
return ready(_that);case ResourceListError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<CatalogItem> items)?  ready,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ResourceListLoading() when loading != null:
return loading();case ResourceListReady() when ready != null:
return ready(_that.items);case ResourceListError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<CatalogItem> items)  ready,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case ResourceListLoading():
return loading();case ResourceListReady():
return ready(_that.items);case ResourceListError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<CatalogItem> items)?  ready,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case ResourceListLoading() when loading != null:
return loading();case ResourceListReady() when ready != null:
return ready(_that.items);case ResourceListError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ResourceListLoading implements ResourceListState {
  const ResourceListLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResourceListState.loading()';
}


}




/// @nodoc


class ResourceListReady implements ResourceListState {
  const ResourceListReady( List<CatalogItem> items): _items = items;
  

 final  List<CatalogItem> _items;
 List<CatalogItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of ResourceListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResourceListReadyCopyWith<ResourceListReady> get copyWith => _$ResourceListReadyCopyWithImpl<ResourceListReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceListReady&&const DeepCollectionEquality().equals(other.items, _items));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'ResourceListState.ready(items: $items)';
}


}

/// @nodoc
abstract mixin class $ResourceListReadyCopyWith<$Res> implements $ResourceListStateCopyWith<$Res> {
  factory $ResourceListReadyCopyWith(ResourceListReady value, $Res Function(ResourceListReady) _then) = _$ResourceListReadyCopyWithImpl;
@useResult
$Res call({
 List<CatalogItem> items
});




}
/// @nodoc
class _$ResourceListReadyCopyWithImpl<$Res>
    implements $ResourceListReadyCopyWith<$Res> {
  _$ResourceListReadyCopyWithImpl(this._self, this._then);

  final ResourceListReady _self;
  final $Res Function(ResourceListReady) _then;

/// Create a copy of ResourceListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(ResourceListReady(
null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogItem>,
  ));
}


}

/// @nodoc


class ResourceListError implements ResourceListState {
  const ResourceListError(this.message);
  

 final  String message;

/// Create a copy of ResourceListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResourceListErrorCopyWith<ResourceListError> get copyWith => _$ResourceListErrorCopyWithImpl<ResourceListError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResourceListError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ResourceListState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $ResourceListErrorCopyWith<$Res> implements $ResourceListStateCopyWith<$Res> {
  factory $ResourceListErrorCopyWith(ResourceListError value, $Res Function(ResourceListError) _then) = _$ResourceListErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$ResourceListErrorCopyWithImpl<$Res>
    implements $ResourceListErrorCopyWith<$Res> {
  _$ResourceListErrorCopyWithImpl(this._self, this._then);

  final ResourceListError _self;
  final $Res Function(ResourceListError) _then;

/// Create a copy of ResourceListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(ResourceListError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
