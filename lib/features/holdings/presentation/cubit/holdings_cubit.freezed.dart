// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'holdings_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HoldingsState {

 HoldingsStatus get status; HoldingsSort get sort; Map<String, Holding> get positions; List<String> get orderedSymbols;
/// Create a copy of HoldingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HoldingsStateCopyWith<HoldingsState> get copyWith => _$HoldingsStateCopyWithImpl<HoldingsState>(this as HoldingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HoldingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HoldingsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&const DeepCollectionEquality().equals(other.positions, _this.positions)&&const DeepCollectionEquality().equals(other.orderedSymbols, _this.orderedSymbols));
}


@override
int get hashCode {
  final _this = this as HoldingsState;
  return Object.hash(runtimeType,_this.status,_this.sort,const DeepCollectionEquality().hash(_this.positions),const DeepCollectionEquality().hash(_this.orderedSymbols));
}

@override
String toString() {
  final _this = this as HoldingsState;
  return 'HoldingsState(status: ${_this.status}, sort: ${_this.sort}, positions: ${_this.positions}, orderedSymbols: ${_this.orderedSymbols})';
}


}

/// @nodoc
abstract mixin class $HoldingsStateCopyWith<$Res>  {
  factory $HoldingsStateCopyWith(HoldingsState value, $Res Function(HoldingsState) _then) = _$HoldingsStateCopyWithImpl;
@useResult
$Res call({
 HoldingsStatus status, HoldingsSort sort, Map<String, Holding> positions, List<String> orderedSymbols
});




}
/// @nodoc
class _$HoldingsStateCopyWithImpl<$Res>
    implements $HoldingsStateCopyWith<$Res> {
  _$HoldingsStateCopyWithImpl(this._self, this._then);

  final HoldingsState _self;
  final $Res Function(HoldingsState) _then;

/// Create a copy of HoldingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? sort = null,Object? positions = null,Object? orderedSymbols = null,}) {
  return _then(HoldingsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HoldingsStatus,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as HoldingsSort,positions: null == positions ? _self.positions : positions // ignore: cast_nullable_to_non_nullable
as Map<String, Holding>,orderedSymbols: null == orderedSymbols ? _self.orderedSymbols : orderedSymbols // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [HoldingsState].
extension HoldingsStatePatterns on HoldingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HoldingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HoldingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HoldingsState value)  $default,){
final _that = this;
switch (_that) {
case _HoldingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HoldingsState value)?  $default,){
final _that = this;
switch (_that) {
case _HoldingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HoldingsStatus status,  HoldingsSort sort,  Map<String, Holding> positions,  List<String> orderedSymbols)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HoldingsState() when $default != null:
return $default(_that.status,_that.sort,_that.positions,_that.orderedSymbols);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HoldingsStatus status,  HoldingsSort sort,  Map<String, Holding> positions,  List<String> orderedSymbols)  $default,) {final _that = this;
switch (_that) {
case _HoldingsState():
return $default(_that.status,_that.sort,_that.positions,_that.orderedSymbols);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HoldingsStatus status,  HoldingsSort sort,  Map<String, Holding> positions,  List<String> orderedSymbols)?  $default,) {final _that = this;
switch (_that) {
case _HoldingsState() when $default != null:
return $default(_that.status,_that.sort,_that.positions,_that.orderedSymbols);case _:
  return null;

}
}

}

/// @nodoc


class _HoldingsState implements HoldingsState {
  const _HoldingsState({this.status = HoldingsStatus.loading, this.sort = HoldingsSort.profitLoss,  Map<String, Holding> positions = const <String, Holding>{},  List<String> orderedSymbols = const <String>[]}): _positions = positions,_orderedSymbols = orderedSymbols;


@override@JsonKey() final  HoldingsStatus status;
@override@JsonKey() final  HoldingsSort sort;
 final  Map<String, Holding> _positions;
@override@JsonKey() Map<String, Holding> get positions {
  if (_positions is EqualUnmodifiableMapView) return _positions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_positions);
}

 final  List<String> _orderedSymbols;
@override@JsonKey() List<String> get orderedSymbols {
  if (_orderedSymbols is EqualUnmodifiableListView) return _orderedSymbols;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orderedSymbols);
}


/// Create a copy of HoldingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HoldingsStateCopyWith<_HoldingsState> get copyWith => __$HoldingsStateCopyWithImpl<_HoldingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HoldingsState&&(identical(other.status, status) || other.status == status)&&(identical(other.sort, sort) || other.sort == sort)&&const DeepCollectionEquality().equals(other.positions, _positions)&&const DeepCollectionEquality().equals(other.orderedSymbols, _orderedSymbols));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,sort,const DeepCollectionEquality().hash(_positions),const DeepCollectionEquality().hash(_orderedSymbols));
}

@override
String toString() {
    return 'HoldingsState(status: $status, sort: $sort, positions: $positions, orderedSymbols: $orderedSymbols)';
}


}

/// @nodoc
abstract mixin class _$HoldingsStateCopyWith<$Res> implements $HoldingsStateCopyWith<$Res> {
  factory _$HoldingsStateCopyWith(_HoldingsState value, $Res Function(_HoldingsState) _then) = __$HoldingsStateCopyWithImpl;
@override @useResult
$Res call({
 HoldingsStatus status, HoldingsSort sort, Map<String, Holding> positions, List<String> orderedSymbols
});




}
/// @nodoc
class __$HoldingsStateCopyWithImpl<$Res>
    implements _$HoldingsStateCopyWith<$Res> {
  __$HoldingsStateCopyWithImpl(this._self, this._then);

  final _HoldingsState _self;
  final $Res Function(_HoldingsState) _then;

/// Create a copy of HoldingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? sort = null,Object? positions = null,Object? orderedSymbols = null,}) {
  return _then(_HoldingsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as HoldingsStatus,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as HoldingsSort,positions: null == positions ? _self._positions : positions // ignore: cast_nullable_to_non_nullable
as Map<String, Holding>,orderedSymbols: null == orderedSymbols ? _self._orderedSymbols : orderedSymbols // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
