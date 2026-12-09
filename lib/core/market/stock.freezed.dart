// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stock.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Stock {

 String get symbol; Money get startingPrice; int get volatilityTicks;
/// Create a copy of Stock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockCopyWith<Stock> get copyWith => _$StockCopyWithImpl<Stock>(this as Stock, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Stock;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Stock&&(identical(other.symbol, _this.symbol) || other.symbol == _this.symbol)&&(identical(other.startingPrice, _this.startingPrice) || other.startingPrice == _this.startingPrice)&&(identical(other.volatilityTicks, _this.volatilityTicks) || other.volatilityTicks == _this.volatilityTicks));
}


@override
int get hashCode {
  final _this = this as Stock;
  return Object.hash(runtimeType,_this.symbol,_this.startingPrice,_this.volatilityTicks);
}

@override
String toString() {
  final _this = this as Stock;
  return 'Stock(symbol: ${_this.symbol}, startingPrice: ${_this.startingPrice}, volatilityTicks: ${_this.volatilityTicks})';
}


}

/// @nodoc
abstract mixin class $StockCopyWith<$Res>  {
  factory $StockCopyWith(Stock value, $Res Function(Stock) _then) = _$StockCopyWithImpl;
@useResult
$Res call({
 String symbol, Money startingPrice, int volatilityTicks
});




}
/// @nodoc
class _$StockCopyWithImpl<$Res>
    implements $StockCopyWith<$Res> {
  _$StockCopyWithImpl(this._self, this._then);

  final Stock _self;
  final $Res Function(Stock) _then;

/// Create a copy of Stock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? symbol = null,Object? startingPrice = null,Object? volatilityTicks = null,}) {
  return _then(Stock(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,startingPrice: null == startingPrice ? _self.startingPrice : startingPrice // ignore: cast_nullable_to_non_nullable
as Money,volatilityTicks: null == volatilityTicks ? _self.volatilityTicks : volatilityTicks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Stock].
extension StockPatterns on Stock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Stock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Stock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Stock value)  $default,){
final _that = this;
switch (_that) {
case _Stock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Stock value)?  $default,){
final _that = this;
switch (_that) {
case _Stock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String symbol,  Money startingPrice,  int volatilityTicks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Stock() when $default != null:
return $default(_that.symbol,_that.startingPrice,_that.volatilityTicks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String symbol,  Money startingPrice,  int volatilityTicks)  $default,) {final _that = this;
switch (_that) {
case _Stock():
return $default(_that.symbol,_that.startingPrice,_that.volatilityTicks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String symbol,  Money startingPrice,  int volatilityTicks)?  $default,) {final _that = this;
switch (_that) {
case _Stock() when $default != null:
return $default(_that.symbol,_that.startingPrice,_that.volatilityTicks);case _:
  return null;

}
}

}

/// @nodoc


class _Stock implements Stock {
  const _Stock({required this.symbol, required this.startingPrice, required this.volatilityTicks});


@override final  String symbol;
@override final  Money startingPrice;
@override final  int volatilityTicks;

/// Create a copy of Stock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockCopyWith<_Stock> get copyWith => __$StockCopyWithImpl<_Stock>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Stock&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.startingPrice, startingPrice) || other.startingPrice == startingPrice)&&(identical(other.volatilityTicks, volatilityTicks) || other.volatilityTicks == volatilityTicks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,symbol,startingPrice,volatilityTicks);
}

@override
String toString() {
    return 'Stock(symbol: $symbol, startingPrice: $startingPrice, volatilityTicks: $volatilityTicks)';
}


}

/// @nodoc
abstract mixin class _$StockCopyWith<$Res> implements $StockCopyWith<$Res> {
  factory _$StockCopyWith(_Stock value, $Res Function(_Stock) _then) = __$StockCopyWithImpl;
@override @useResult
$Res call({
 String symbol, Money startingPrice, int volatilityTicks
});




}
/// @nodoc
class __$StockCopyWithImpl<$Res>
    implements _$StockCopyWith<$Res> {
  __$StockCopyWithImpl(this._self, this._then);

  final _Stock _self;
  final $Res Function(_Stock) _then;

/// Create a copy of Stock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? symbol = null,Object? startingPrice = null,Object? volatilityTicks = null,}) {
  return _then(_Stock(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,startingPrice: null == startingPrice ? _self.startingPrice : startingPrice // ignore: cast_nullable_to_non_nullable
as Money,volatilityTicks: null == volatilityTicks ? _self.volatilityTicks : volatilityTicks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
