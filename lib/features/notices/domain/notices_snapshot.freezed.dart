// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticesSnapshot {

 DateTime get serverTime; List<Notice> get notices;
/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesSnapshotCopyWith<NoticesSnapshot> get copyWith => _$NoticesSnapshotCopyWithImpl<NoticesSnapshot>(this as NoticesSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticesSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesSnapshot&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&const DeepCollectionEquality().equals(other.notices, _this.notices));
}


@override
int get hashCode {
  final _this = this as NoticesSnapshot;
  return Object.hash(runtimeType,_this.serverTime,const DeepCollectionEquality().hash(_this.notices));
}

@override
String toString() {
  final _this = this as NoticesSnapshot;
  return 'NoticesSnapshot(serverTime: ${_this.serverTime}, notices: ${_this.notices})';
}


}

/// @nodoc
abstract mixin class $NoticesSnapshotCopyWith<$Res>  {
  factory $NoticesSnapshotCopyWith(NoticesSnapshot value, $Res Function(NoticesSnapshot) _then) = _$NoticesSnapshotCopyWithImpl;
@useResult
$Res call({
 DateTime serverTime, List<Notice> notices
});




}
/// @nodoc
class _$NoticesSnapshotCopyWithImpl<$Res>
    implements $NoticesSnapshotCopyWith<$Res> {
  _$NoticesSnapshotCopyWithImpl(this._self, this._then);

  final NoticesSnapshot _self;
  final $Res Function(NoticesSnapshot) _then;

/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(NoticesSnapshot(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesSnapshot].
extension NoticesSnapshotPatterns on NoticesSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _NoticesSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime serverTime,  List<Notice> notices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime serverTime,  List<Notice> notices)  $default,) {final _that = this;
switch (_that) {
case _NoticesSnapshot():
return $default(_that.serverTime,_that.notices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime serverTime,  List<Notice> notices)?  $default,) {final _that = this;
switch (_that) {
case _NoticesSnapshot() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
  return null;

}
}

}

/// @nodoc


class _NoticesSnapshot implements NoticesSnapshot {
  const _NoticesSnapshot({required this.serverTime, required  List<Notice> notices}): _notices = notices;
  

@override final  DateTime serverTime;
 final  List<Notice> _notices;
@override List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}


/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesSnapshotCopyWith<_NoticesSnapshot> get copyWith => __$NoticesSnapshotCopyWithImpl<_NoticesSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesSnapshot&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.notices, _notices));
}


@override
int get hashCode {
    return Object.hash(runtimeType,serverTime,const DeepCollectionEquality().hash(_notices));
}

@override
String toString() {
    return 'NoticesSnapshot(serverTime: $serverTime, notices: $notices)';
}


}

/// @nodoc
abstract mixin class _$NoticesSnapshotCopyWith<$Res> implements $NoticesSnapshotCopyWith<$Res> {
  factory _$NoticesSnapshotCopyWith(_NoticesSnapshot value, $Res Function(_NoticesSnapshot) _then) = __$NoticesSnapshotCopyWithImpl;
@override @useResult
$Res call({
 DateTime serverTime, List<Notice> notices
});




}
/// @nodoc
class __$NoticesSnapshotCopyWithImpl<$Res>
    implements _$NoticesSnapshotCopyWith<$Res> {
  __$NoticesSnapshotCopyWithImpl(this._self, this._then);

  final _NoticesSnapshot _self;
  final $Res Function(_NoticesSnapshot) _then;

/// Create a copy of NoticesSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(_NoticesSnapshot(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,
  ));
}


}

// dart format on
