// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'quote.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Quote {

 String get symbol; Money get ltp; Money get prevClose; Money get change; int get changePct; QuoteDirection get direction; int get seq;
/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteCopyWith<Quote> get copyWith => _$QuoteCopyWithImpl<Quote>(this as Quote, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Quote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Quote&&(identical(other.symbol, _this.symbol) || other.symbol == _this.symbol)&&(identical(other.ltp, _this.ltp) || other.ltp == _this.ltp)&&(identical(other.prevClose, _this.prevClose) || other.prevClose == _this.prevClose)&&(identical(other.change, _this.change) || other.change == _this.change)&&(identical(other.changePct, _this.changePct) || other.changePct == _this.changePct)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.seq, _this.seq) || other.seq == _this.seq));
}


@override
int get hashCode {
  final _this = this as Quote;
  return Object.hash(runtimeType,_this.symbol,_this.ltp,_this.prevClose,_this.change,_this.changePct,_this.direction,_this.seq);
}

@override
String toString() {
  final _this = this as Quote;
  return 'Quote(symbol: ${_this.symbol}, ltp: ${_this.ltp}, prevClose: ${_this.prevClose}, change: ${_this.change}, changePct: ${_this.changePct}, direction: ${_this.direction}, seq: ${_this.seq})';
}


}

/// @nodoc
abstract mixin class $QuoteCopyWith<$Res>  {
  factory $QuoteCopyWith(Quote value, $Res Function(Quote) _then) = _$QuoteCopyWithImpl;
@useResult
$Res call({
 String symbol, Money ltp, Money prevClose, Money change, int changePct, QuoteDirection direction, int seq
});




}
/// @nodoc
class _$QuoteCopyWithImpl<$Res>
    implements $QuoteCopyWith<$Res> {
  _$QuoteCopyWithImpl(this._self, this._then);

  final Quote _self;
  final $Res Function(Quote) _then;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? symbol = null,Object? ltp = null,Object? prevClose = null,Object? change = null,Object? changePct = null,Object? direction = null,Object? seq = null,}) {
  return _then(Quote(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,ltp: null == ltp ? _self.ltp : ltp // ignore: cast_nullable_to_non_nullable
as Money,prevClose: null == prevClose ? _self.prevClose : prevClose // ignore: cast_nullable_to_non_nullable
as Money,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as Money,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as int,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as QuoteDirection,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Quote].
extension QuotePatterns on Quote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Quote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Quote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Quote value)  $default,){
final _that = this;
switch (_that) {
case _Quote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Quote value)?  $default,){
final _that = this;
switch (_that) {
case _Quote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String symbol,  Money ltp,  Money prevClose,  Money change,  int changePct,  QuoteDirection direction,  int seq)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that.symbol,_that.ltp,_that.prevClose,_that.change,_that.changePct,_that.direction,_that.seq);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String symbol,  Money ltp,  Money prevClose,  Money change,  int changePct,  QuoteDirection direction,  int seq)  $default,) {final _that = this;
switch (_that) {
case _Quote():
return $default(_that.symbol,_that.ltp,_that.prevClose,_that.change,_that.changePct,_that.direction,_that.seq);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String symbol,  Money ltp,  Money prevClose,  Money change,  int changePct,  QuoteDirection direction,  int seq)?  $default,) {final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that.symbol,_that.ltp,_that.prevClose,_that.change,_that.changePct,_that.direction,_that.seq);case _:
  return null;

}
}

}

/// @nodoc


class _Quote implements Quote {
  const _Quote({required this.symbol, required this.ltp, required this.prevClose, required this.change, required this.changePct, required this.direction, required this.seq});


@override final  String symbol;
@override final  Money ltp;
@override final  Money prevClose;
@override final  Money change;
@override final  int changePct;
@override final  QuoteDirection direction;
@override final  int seq;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteCopyWith<_Quote> get copyWith => __$QuoteCopyWithImpl<_Quote>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Quote&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.ltp, ltp) || other.ltp == ltp)&&(identical(other.prevClose, prevClose) || other.prevClose == prevClose)&&(identical(other.change, change) || other.change == change)&&(identical(other.changePct, changePct) || other.changePct == changePct)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.seq, seq) || other.seq == seq));
}


@override
int get hashCode {
    return Object.hash(runtimeType,symbol,ltp,prevClose,change,changePct,direction,seq);
}

@override
String toString() {
    return 'Quote(symbol: $symbol, ltp: $ltp, prevClose: $prevClose, change: $change, changePct: $changePct, direction: $direction, seq: $seq)';
}


}

/// @nodoc
abstract mixin class _$QuoteCopyWith<$Res> implements $QuoteCopyWith<$Res> {
  factory _$QuoteCopyWith(_Quote value, $Res Function(_Quote) _then) = __$QuoteCopyWithImpl;
@override @useResult
$Res call({
 String symbol, Money ltp, Money prevClose, Money change, int changePct, QuoteDirection direction, int seq
});




}
/// @nodoc
class __$QuoteCopyWithImpl<$Res>
    implements _$QuoteCopyWith<$Res> {
  __$QuoteCopyWithImpl(this._self, this._then);

  final _Quote _self;
  final $Res Function(_Quote) _then;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? symbol = null,Object? ltp = null,Object? prevClose = null,Object? change = null,Object? changePct = null,Object? direction = null,Object? seq = null,}) {
  return _then(_Quote(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,ltp: null == ltp ? _self.ltp : ltp // ignore: cast_nullable_to_non_nullable
as Money,prevClose: null == prevClose ? _self.prevClose : prevClose // ignore: cast_nullable_to_non_nullable
as Money,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as Money,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as int,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as QuoteDirection,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
