// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_feed_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NoticeFeedModel {

@JsonKey(name: 'server_time') DateTime get serverTime; List<NoticeModel> get notices;
/// Create a copy of NoticeFeedModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeFeedModelCopyWith<NoticeFeedModel> get copyWith => _$NoticeFeedModelCopyWithImpl<NoticeFeedModel>(this as NoticeFeedModel, _$identity);

  /// Serializes this NoticeFeedModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticeFeedModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFeedModel&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&const DeepCollectionEquality().equals(other.notices, _this.notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticeFeedModel;
  return Object.hash(runtimeType,_this.serverTime,const DeepCollectionEquality().hash(_this.notices));
}

@override
String toString() {
  final _this = this as NoticeFeedModel;
  return 'NoticeFeedModel(serverTime: ${_this.serverTime}, notices: ${_this.notices})';
}


}

/// @nodoc
abstract mixin class $NoticeFeedModelCopyWith<$Res>  {
  factory $NoticeFeedModelCopyWith(NoticeFeedModel value, $Res Function(NoticeFeedModel) _then) = _$NoticeFeedModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'server_time') DateTime serverTime, List<NoticeModel> notices
});




}
/// @nodoc
class _$NoticeFeedModelCopyWithImpl<$Res>
    implements $NoticeFeedModelCopyWith<$Res> {
  _$NoticeFeedModelCopyWithImpl(this._self, this._then);

  final NoticeFeedModel _self;
  final $Res Function(NoticeFeedModel) _then;

/// Create a copy of NoticeFeedModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(NoticeFeedModel(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeFeedModel].
extension NoticeFeedModelPatterns on NoticeFeedModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeFeedModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeFeedModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeFeedModel value)  $default,){
final _that = this;
switch (_that) {
case _NoticeFeedModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeFeedModel value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeFeedModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'server_time')  DateTime serverTime,  List<NoticeModel> notices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeFeedModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'server_time')  DateTime serverTime,  List<NoticeModel> notices)  $default,) {final _that = this;
switch (_that) {
case _NoticeFeedModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'server_time')  DateTime serverTime,  List<NoticeModel> notices)?  $default,) {final _that = this;
switch (_that) {
case _NoticeFeedModel() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticeFeedModel extends NoticeFeedModel {
  const _NoticeFeedModel({@JsonKey(name: 'server_time') required this.serverTime, required  List<NoticeModel> notices}): _notices = notices,super._();
  factory _NoticeFeedModel.fromJson(Map<String, dynamic> json) => _$NoticeFeedModelFromJson(json);

@override@JsonKey(name: 'server_time') final  DateTime serverTime;
 final  List<NoticeModel> _notices;
@override List<NoticeModel> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}


/// Create a copy of NoticeFeedModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeFeedModelCopyWith<_NoticeFeedModel> get copyWith => __$NoticeFeedModelCopyWithImpl<_NoticeFeedModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticeFeedModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeFeedModel&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.notices, _notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serverTime,const DeepCollectionEquality().hash(_notices));
}

@override
String toString() {
    return 'NoticeFeedModel(serverTime: $serverTime, notices: $notices)';
}


}

/// @nodoc
abstract mixin class _$NoticeFeedModelCopyWith<$Res> implements $NoticeFeedModelCopyWith<$Res> {
  factory _$NoticeFeedModelCopyWith(_NoticeFeedModel value, $Res Function(_NoticeFeedModel) _then) = __$NoticeFeedModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'server_time') DateTime serverTime, List<NoticeModel> notices
});




}
/// @nodoc
class __$NoticeFeedModelCopyWithImpl<$Res>
    implements _$NoticeFeedModelCopyWith<$Res> {
  __$NoticeFeedModelCopyWithImpl(this._self, this._then);

  final _NoticeFeedModel _self;
  final $Res Function(_NoticeFeedModel) _then;

/// Create a copy of NoticeFeedModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(_NoticeFeedModel(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeModel>,
  ));
}


}

// dart format on
