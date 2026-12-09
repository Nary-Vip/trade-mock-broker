// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderFailure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderFailure()';
}


}

/// @nodoc
class $OrderFailureCopyWith<$Res>  {
$OrderFailureCopyWith(OrderFailure _, $Res Function(OrderFailure) __);
}


/// Adds pattern-matching-related methods to [OrderFailure].
extension OrderFailurePatterns on OrderFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InvalidOrderQuantity value)?  invalidQuantity,TResult Function( InsufficientOrderBalance value)?  insufficientBalance,TResult Function( InsufficientOrderShares value)?  insufficientShares,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InvalidOrderQuantity() when invalidQuantity != null:
return invalidQuantity(_that);case InsufficientOrderBalance() when insufficientBalance != null:
return insufficientBalance(_that);case InsufficientOrderShares() when insufficientShares != null:
return insufficientShares(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InvalidOrderQuantity value)  invalidQuantity,required TResult Function( InsufficientOrderBalance value)  insufficientBalance,required TResult Function( InsufficientOrderShares value)  insufficientShares,}){
final _that = this;
switch (_that) {
case InvalidOrderQuantity():
return invalidQuantity(_that);case InsufficientOrderBalance():
return insufficientBalance(_that);case InsufficientOrderShares():
return insufficientShares(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InvalidOrderQuantity value)?  invalidQuantity,TResult? Function( InsufficientOrderBalance value)?  insufficientBalance,TResult? Function( InsufficientOrderShares value)?  insufficientShares,}){
final _that = this;
switch (_that) {
case InvalidOrderQuantity() when invalidQuantity != null:
return invalidQuantity(_that);case InsufficientOrderBalance() when insufficientBalance != null:
return insufficientBalance(_that);case InsufficientOrderShares() when insufficientShares != null:
return insufficientShares(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  invalidQuantity,TResult Function( Money requiredAmount,  Money balance)?  insufficientBalance,TResult Function( int heldQuantity)?  insufficientShares,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InvalidOrderQuantity() when invalidQuantity != null:
return invalidQuantity();case InsufficientOrderBalance() when insufficientBalance != null:
return insufficientBalance(_that.requiredAmount,_that.balance);case InsufficientOrderShares() when insufficientShares != null:
return insufficientShares(_that.heldQuantity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  invalidQuantity,required TResult Function( Money requiredAmount,  Money balance)  insufficientBalance,required TResult Function( int heldQuantity)  insufficientShares,}) {final _that = this;
switch (_that) {
case InvalidOrderQuantity():
return invalidQuantity();case InsufficientOrderBalance():
return insufficientBalance(_that.requiredAmount,_that.balance);case InsufficientOrderShares():
return insufficientShares(_that.heldQuantity);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  invalidQuantity,TResult? Function( Money requiredAmount,  Money balance)?  insufficientBalance,TResult? Function( int heldQuantity)?  insufficientShares,}) {final _that = this;
switch (_that) {
case InvalidOrderQuantity() when invalidQuantity != null:
return invalidQuantity();case InsufficientOrderBalance() when insufficientBalance != null:
return insufficientBalance(_that.requiredAmount,_that.balance);case InsufficientOrderShares() when insufficientShares != null:
return insufficientShares(_that.heldQuantity);case _:
  return null;

}
}

}

/// @nodoc


class InvalidOrderQuantity implements OrderFailure {
  const InvalidOrderQuantity();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InvalidOrderQuantity);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderFailure.invalidQuantity()';
}


}




/// @nodoc


class InsufficientOrderBalance implements OrderFailure {
  const InsufficientOrderBalance({required this.requiredAmount, required this.balance});


 final  Money requiredAmount;
 final  Money balance;

/// Create a copy of OrderFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InsufficientOrderBalanceCopyWith<InsufficientOrderBalance> get copyWith => _$InsufficientOrderBalanceCopyWithImpl<InsufficientOrderBalance>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InsufficientOrderBalance&&(identical(other.requiredAmount, requiredAmount) || other.requiredAmount == requiredAmount)&&(identical(other.balance, balance) || other.balance == balance));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requiredAmount,balance);
}

@override
String toString() {
    return 'OrderFailure.insufficientBalance(requiredAmount: $requiredAmount, balance: $balance)';
}


}

/// @nodoc
abstract mixin class $InsufficientOrderBalanceCopyWith<$Res> implements $OrderFailureCopyWith<$Res> {
  factory $InsufficientOrderBalanceCopyWith(InsufficientOrderBalance value, $Res Function(InsufficientOrderBalance) _then) = _$InsufficientOrderBalanceCopyWithImpl;
@useResult
$Res call({
 Money requiredAmount, Money balance
});




}
/// @nodoc
class _$InsufficientOrderBalanceCopyWithImpl<$Res>
    implements $InsufficientOrderBalanceCopyWith<$Res> {
  _$InsufficientOrderBalanceCopyWithImpl(this._self, this._then);

  final InsufficientOrderBalance _self;
  final $Res Function(InsufficientOrderBalance) _then;

/// Create a copy of OrderFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requiredAmount = null,Object? balance = null,}) {
  return _then(InsufficientOrderBalance(
requiredAmount: null == requiredAmount ? _self.requiredAmount : requiredAmount // ignore: cast_nullable_to_non_nullable
as Money,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as Money,
  ));
}


}

/// @nodoc


class InsufficientOrderShares implements OrderFailure {
  const InsufficientOrderShares(this.heldQuantity);


 final  int heldQuantity;

/// Create a copy of OrderFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InsufficientOrderSharesCopyWith<InsufficientOrderShares> get copyWith => _$InsufficientOrderSharesCopyWithImpl<InsufficientOrderShares>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InsufficientOrderShares&&(identical(other.heldQuantity, heldQuantity) || other.heldQuantity == heldQuantity));
}


@override
int get hashCode {
    return Object.hash(runtimeType,heldQuantity);
}

@override
String toString() {
    return 'OrderFailure.insufficientShares(heldQuantity: $heldQuantity)';
}


}

/// @nodoc
abstract mixin class $InsufficientOrderSharesCopyWith<$Res> implements $OrderFailureCopyWith<$Res> {
  factory $InsufficientOrderSharesCopyWith(InsufficientOrderShares value, $Res Function(InsufficientOrderShares) _then) = _$InsufficientOrderSharesCopyWithImpl;
@useResult
$Res call({
 int heldQuantity
});




}
/// @nodoc
class _$InsufficientOrderSharesCopyWithImpl<$Res>
    implements $InsufficientOrderSharesCopyWith<$Res> {
  _$InsufficientOrderSharesCopyWithImpl(this._self, this._then);

  final InsufficientOrderShares _self;
  final $Res Function(InsufficientOrderShares) _then;

/// Create a copy of OrderFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? heldQuantity = null,}) {
  return _then(InsufficientOrderShares(
null == heldQuantity ? _self.heldQuantity : heldQuantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
