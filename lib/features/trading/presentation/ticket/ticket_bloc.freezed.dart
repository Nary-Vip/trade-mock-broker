// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ticket_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TicketEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TicketEvent()';
}


}

/// @nodoc
class $TicketEventCopyWith<$Res>  {
$TicketEventCopyWith(TicketEvent _, $Res Function(TicketEvent) __);
}


/// Adds pattern-matching-related methods to [TicketEvent].
extension TicketEventPatterns on TicketEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TicketOpened value)?  opened,TResult Function( TicketQuantityChanged value)?  quantityChanged,TResult Function( TicketSideChanged value)?  sideChanged,TResult Function( TicketSubmitted value)?  submitted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TicketOpened() when opened != null:
return opened(_that);case TicketQuantityChanged() when quantityChanged != null:
return quantityChanged(_that);case TicketSideChanged() when sideChanged != null:
return sideChanged(_that);case TicketSubmitted() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TicketOpened value)  opened,required TResult Function( TicketQuantityChanged value)  quantityChanged,required TResult Function( TicketSideChanged value)  sideChanged,required TResult Function( TicketSubmitted value)  submitted,}){
final _that = this;
switch (_that) {
case TicketOpened():
return opened(_that);case TicketQuantityChanged():
return quantityChanged(_that);case TicketSideChanged():
return sideChanged(_that);case TicketSubmitted():
return submitted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TicketOpened value)?  opened,TResult? Function( TicketQuantityChanged value)?  quantityChanged,TResult? Function( TicketSideChanged value)?  sideChanged,TResult? Function( TicketSubmitted value)?  submitted,}){
final _that = this;
switch (_that) {
case TicketOpened() when opened != null:
return opened(_that);case TicketQuantityChanged() when quantityChanged != null:
return quantityChanged(_that);case TicketSideChanged() when sideChanged != null:
return sideChanged(_that);case TicketSubmitted() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  opened,TResult Function( String rawText)?  quantityChanged,TResult Function( OrderSide side)?  sideChanged,TResult Function()?  submitted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TicketOpened() when opened != null:
return opened();case TicketQuantityChanged() when quantityChanged != null:
return quantityChanged(_that.rawText);case TicketSideChanged() when sideChanged != null:
return sideChanged(_that.side);case TicketSubmitted() when submitted != null:
return submitted();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  opened,required TResult Function( String rawText)  quantityChanged,required TResult Function( OrderSide side)  sideChanged,required TResult Function()  submitted,}) {final _that = this;
switch (_that) {
case TicketOpened():
return opened();case TicketQuantityChanged():
return quantityChanged(_that.rawText);case TicketSideChanged():
return sideChanged(_that.side);case TicketSubmitted():
return submitted();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  opened,TResult? Function( String rawText)?  quantityChanged,TResult? Function( OrderSide side)?  sideChanged,TResult? Function()?  submitted,}) {final _that = this;
switch (_that) {
case TicketOpened() when opened != null:
return opened();case TicketQuantityChanged() when quantityChanged != null:
return quantityChanged(_that.rawText);case TicketSideChanged() when sideChanged != null:
return sideChanged(_that.side);case TicketSubmitted() when submitted != null:
return submitted();case _:
  return null;

}
}

}

/// @nodoc


class TicketOpened implements TicketEvent {
  const TicketOpened();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketOpened);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TicketEvent.opened()';
}


}




/// @nodoc


class TicketQuantityChanged implements TicketEvent {
  const TicketQuantityChanged(this.rawText);


 final  String rawText;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketQuantityChangedCopyWith<TicketQuantityChanged> get copyWith => _$TicketQuantityChangedCopyWithImpl<TicketQuantityChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketQuantityChanged&&(identical(other.rawText, rawText) || other.rawText == rawText));
}


@override
int get hashCode {
    return Object.hash(runtimeType,rawText);
}

@override
String toString() {
    return 'TicketEvent.quantityChanged(rawText: $rawText)';
}


}

/// @nodoc
abstract mixin class $TicketQuantityChangedCopyWith<$Res> implements $TicketEventCopyWith<$Res> {
  factory $TicketQuantityChangedCopyWith(TicketQuantityChanged value, $Res Function(TicketQuantityChanged) _then) = _$TicketQuantityChangedCopyWithImpl;
@useResult
$Res call({
 String rawText
});




}
/// @nodoc
class _$TicketQuantityChangedCopyWithImpl<$Res>
    implements $TicketQuantityChangedCopyWith<$Res> {
  _$TicketQuantityChangedCopyWithImpl(this._self, this._then);

  final TicketQuantityChanged _self;
  final $Res Function(TicketQuantityChanged) _then;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? rawText = null,}) {
  return _then(TicketQuantityChanged(
null == rawText ? _self.rawText : rawText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class TicketSideChanged implements TicketEvent {
  const TicketSideChanged(this.side);


 final  OrderSide side;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketSideChangedCopyWith<TicketSideChanged> get copyWith => _$TicketSideChangedCopyWithImpl<TicketSideChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketSideChanged&&(identical(other.side, side) || other.side == side));
}


@override
int get hashCode {
    return Object.hash(runtimeType,side);
}

@override
String toString() {
    return 'TicketEvent.sideChanged(side: $side)';
}


}

/// @nodoc
abstract mixin class $TicketSideChangedCopyWith<$Res> implements $TicketEventCopyWith<$Res> {
  factory $TicketSideChangedCopyWith(TicketSideChanged value, $Res Function(TicketSideChanged) _then) = _$TicketSideChangedCopyWithImpl;
@useResult
$Res call({
 OrderSide side
});




}
/// @nodoc
class _$TicketSideChangedCopyWithImpl<$Res>
    implements $TicketSideChangedCopyWith<$Res> {
  _$TicketSideChangedCopyWithImpl(this._self, this._then);

  final TicketSideChanged _self;
  final $Res Function(TicketSideChanged) _then;

/// Create a copy of TicketEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? side = null,}) {
  return _then(TicketSideChanged(
null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as OrderSide,
  ));
}


}

/// @nodoc


class TicketSubmitted implements TicketEvent {
  const TicketSubmitted();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TicketEvent.submitted()';
}


}




/// @nodoc
mixin _$TicketState {

 OrderSide get side; TicketStatus get status; TicketAccount? get account; String get quantityText; int? get quantity; String? get quantityError; String? get accountError; String? get submissionError; Order? get order;
/// Create a copy of TicketState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TicketStateCopyWith<TicketState> get copyWith => _$TicketStateCopyWithImpl<TicketState>(this as TicketState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TicketState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TicketState&&(identical(other.side, _this.side) || other.side == _this.side)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.quantityText, _this.quantityText) || other.quantityText == _this.quantityText)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.quantityError, _this.quantityError) || other.quantityError == _this.quantityError)&&(identical(other.accountError, _this.accountError) || other.accountError == _this.accountError)&&(identical(other.submissionError, _this.submissionError) || other.submissionError == _this.submissionError)&&(identical(other.order, _this.order) || other.order == _this.order));
}


@override
int get hashCode {
  final _this = this as TicketState;
  return Object.hash(runtimeType,_this.side,_this.status,_this.account,_this.quantityText,_this.quantity,_this.quantityError,_this.accountError,_this.submissionError,_this.order);
}

@override
String toString() {
  final _this = this as TicketState;
  return 'TicketState(side: ${_this.side}, status: ${_this.status}, account: ${_this.account}, quantityText: ${_this.quantityText}, quantity: ${_this.quantity}, quantityError: ${_this.quantityError}, accountError: ${_this.accountError}, submissionError: ${_this.submissionError}, order: ${_this.order})';
}


}

/// @nodoc
abstract mixin class $TicketStateCopyWith<$Res>  {
  factory $TicketStateCopyWith(TicketState value, $Res Function(TicketState) _then) = _$TicketStateCopyWithImpl;
@useResult
$Res call({
 OrderSide side, TicketStatus status, TicketAccount? account, String quantityText, int? quantity, String? quantityError, String? accountError, String? submissionError, Order? order
});


$OrderCopyWith<$Res>? get order;

}
/// @nodoc
class _$TicketStateCopyWithImpl<$Res>
    implements $TicketStateCopyWith<$Res> {
  _$TicketStateCopyWithImpl(this._self, this._then);

  final TicketState _self;
  final $Res Function(TicketState) _then;

/// Create a copy of TicketState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? side = null,Object? status = null,Object? account = freezed,Object? quantityText = null,Object? quantity = freezed,Object? quantityError = freezed,Object? accountError = freezed,Object? submissionError = freezed,Object? order = freezed,}) {
  return _then(TicketState(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as OrderSide,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as TicketAccount?,quantityText: null == quantityText ? _self.quantityText : quantityText // ignore: cast_nullable_to_non_nullable
as String,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int?,quantityError: freezed == quantityError ? _self.quantityError : quantityError // ignore: cast_nullable_to_non_nullable
as String?,accountError: freezed == accountError ? _self.accountError : accountError // ignore: cast_nullable_to_non_nullable
as String?,submissionError: freezed == submissionError ? _self.submissionError : submissionError // ignore: cast_nullable_to_non_nullable
as String?,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order?,
  ));
}
/// Create a copy of TicketState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res>? get order {
    if (_self.order == null) {
    return null;
  }

  return $OrderCopyWith<$Res>(_self.order!, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}


/// Adds pattern-matching-related methods to [TicketState].
extension TicketStatePatterns on TicketState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TicketState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TicketState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TicketState value)  $default,){
final _that = this;
switch (_that) {
case _TicketState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TicketState value)?  $default,){
final _that = this;
switch (_that) {
case _TicketState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrderSide side,  TicketStatus status,  TicketAccount? account,  String quantityText,  int? quantity,  String? quantityError,  String? accountError,  String? submissionError,  Order? order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TicketState() when $default != null:
return $default(_that.side,_that.status,_that.account,_that.quantityText,_that.quantity,_that.quantityError,_that.accountError,_that.submissionError,_that.order);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrderSide side,  TicketStatus status,  TicketAccount? account,  String quantityText,  int? quantity,  String? quantityError,  String? accountError,  String? submissionError,  Order? order)  $default,) {final _that = this;
switch (_that) {
case _TicketState():
return $default(_that.side,_that.status,_that.account,_that.quantityText,_that.quantity,_that.quantityError,_that.accountError,_that.submissionError,_that.order);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrderSide side,  TicketStatus status,  TicketAccount? account,  String quantityText,  int? quantity,  String? quantityError,  String? accountError,  String? submissionError,  Order? order)?  $default,) {final _that = this;
switch (_that) {
case _TicketState() when $default != null:
return $default(_that.side,_that.status,_that.account,_that.quantityText,_that.quantity,_that.quantityError,_that.accountError,_that.submissionError,_that.order);case _:
  return null;

}
}

}

/// @nodoc


class _TicketState extends TicketState {
  const _TicketState({required this.side, this.status = TicketStatus.loading, this.account, this.quantityText = '', this.quantity, this.quantityError, this.accountError, this.submissionError, this.order}): super._();


@override final  OrderSide side;
@override@JsonKey() final  TicketStatus status;
@override final  TicketAccount? account;
@override@JsonKey() final  String quantityText;
@override final  int? quantity;
@override final  String? quantityError;
@override final  String? accountError;
@override final  String? submissionError;
@override final  Order? order;

/// Create a copy of TicketState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TicketStateCopyWith<_TicketState> get copyWith => __$TicketStateCopyWithImpl<_TicketState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TicketState&&(identical(other.side, side) || other.side == side)&&(identical(other.status, status) || other.status == status)&&(identical(other.account, account) || other.account == account)&&(identical(other.quantityText, quantityText) || other.quantityText == quantityText)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.quantityError, quantityError) || other.quantityError == quantityError)&&(identical(other.accountError, accountError) || other.accountError == accountError)&&(identical(other.submissionError, submissionError) || other.submissionError == submissionError)&&(identical(other.order, order) || other.order == order));
}


@override
int get hashCode {
    return Object.hash(runtimeType,side,status,account,quantityText,quantity,quantityError,accountError,submissionError,order);
}

@override
String toString() {
    return 'TicketState(side: $side, status: $status, account: $account, quantityText: $quantityText, quantity: $quantity, quantityError: $quantityError, accountError: $accountError, submissionError: $submissionError, order: $order)';
}


}

/// @nodoc
abstract mixin class _$TicketStateCopyWith<$Res> implements $TicketStateCopyWith<$Res> {
  factory _$TicketStateCopyWith(_TicketState value, $Res Function(_TicketState) _then) = __$TicketStateCopyWithImpl;
@override @useResult
$Res call({
 OrderSide side, TicketStatus status, TicketAccount? account, String quantityText, int? quantity, String? quantityError, String? accountError, String? submissionError, Order? order
});


@override $OrderCopyWith<$Res>? get order;

}
/// @nodoc
class __$TicketStateCopyWithImpl<$Res>
    implements _$TicketStateCopyWith<$Res> {
  __$TicketStateCopyWithImpl(this._self, this._then);

  final _TicketState _self;
  final $Res Function(_TicketState) _then;

/// Create a copy of TicketState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? side = null,Object? status = null,Object? account = freezed,Object? quantityText = null,Object? quantity = freezed,Object? quantityError = freezed,Object? accountError = freezed,Object? submissionError = freezed,Object? order = freezed,}) {
  return _then(_TicketState(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as OrderSide,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TicketStatus,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as TicketAccount?,quantityText: null == quantityText ? _self.quantityText : quantityText // ignore: cast_nullable_to_non_nullable
as String,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int?,quantityError: freezed == quantityError ? _self.quantityError : quantityError // ignore: cast_nullable_to_non_nullable
as String?,accountError: freezed == accountError ? _self.accountError : accountError // ignore: cast_nullable_to_non_nullable
as String?,submissionError: freezed == submissionError ? _self.submissionError : submissionError // ignore: cast_nullable_to_non_nullable
as String?,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order?,
  ));
}

/// Create a copy of TicketState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res>? get order {
    if (_self.order == null) {
    return null;
  }

  return $OrderCopyWith<$Res>(_self.order!, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}

// dart format on
