// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit_reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$HabitReminder {
  bool get enabled => throw _privateConstructorUsedError;
  List<int> get weekdays => throw _privateConstructorUsedError;
  int get hour => throw _privateConstructorUsedError;
  int get minute => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $HabitReminderCopyWith<HabitReminder> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HabitReminderCopyWith<$Res> {
  factory $HabitReminderCopyWith(
          HabitReminder value, $Res Function(HabitReminder) then) =
      _$HabitReminderCopyWithImpl<$Res, HabitReminder>;
  @useResult
  $Res call({bool enabled, List<int> weekdays, int hour, int minute});
}

/// @nodoc
class _$HabitReminderCopyWithImpl<$Res, $Val extends HabitReminder>
    implements $HabitReminderCopyWith<$Res> {
  _$HabitReminderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? enabled = null,
    Object? weekdays = null,
    Object? hour = null,
    Object? minute = null,
  }) {
    return _then(_value.copyWith(
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
      weekdays: null == weekdays
          ? _value.weekdays
          : weekdays // ignore: cast_nullable_to_non_nullable
              as List<int>,
      hour: null == hour
          ? _value.hour
          : hour // ignore: cast_nullable_to_non_nullable
              as int,
      minute: null == minute
          ? _value.minute
          : minute // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$HabitReminderImplCopyWith<$Res>
    implements $HabitReminderCopyWith<$Res> {
  factory _$$HabitReminderImplCopyWith(
          _$HabitReminderImpl value, $Res Function(_$HabitReminderImpl) then) =
      __$$HabitReminderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({bool enabled, List<int> weekdays, int hour, int minute});
}

/// @nodoc
class __$$HabitReminderImplCopyWithImpl<$Res>
    extends _$HabitReminderCopyWithImpl<$Res, _$HabitReminderImpl>
    implements _$$HabitReminderImplCopyWith<$Res> {
  __$$HabitReminderImplCopyWithImpl(
      _$HabitReminderImpl _value, $Res Function(_$HabitReminderImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? enabled = null,
    Object? weekdays = null,
    Object? hour = null,
    Object? minute = null,
  }) {
    return _then(_$HabitReminderImpl(
      enabled: null == enabled
          ? _value.enabled
          : enabled // ignore: cast_nullable_to_non_nullable
              as bool,
      weekdays: null == weekdays
          ? _value._weekdays
          : weekdays // ignore: cast_nullable_to_non_nullable
              as List<int>,
      hour: null == hour
          ? _value.hour
          : hour // ignore: cast_nullable_to_non_nullable
              as int,
      minute: null == minute
          ? _value.minute
          : minute // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$HabitReminderImpl extends _HabitReminder {
  const _$HabitReminderImpl(
      {this.enabled = false,
      final List<int> weekdays = const <int>[],
      this.hour = 9,
      this.minute = 0})
      : _weekdays = weekdays,
        super._();

  @override
  @JsonKey()
  final bool enabled;
  final List<int> _weekdays;
  @override
  @JsonKey()
  List<int> get weekdays {
    if (_weekdays is EqualUnmodifiableListView) return _weekdays;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_weekdays);
  }

  @override
  @JsonKey()
  final int hour;
  @override
  @JsonKey()
  final int minute;

  @override
  String toString() {
    return 'HabitReminder(enabled: $enabled, weekdays: $weekdays, hour: $hour, minute: $minute)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HabitReminderImpl &&
            (identical(other.enabled, enabled) || other.enabled == enabled) &&
            const DeepCollectionEquality().equals(other._weekdays, _weekdays) &&
            (identical(other.hour, hour) || other.hour == hour) &&
            (identical(other.minute, minute) || other.minute == minute));
  }

  @override
  int get hashCode => Object.hash(runtimeType, enabled,
      const DeepCollectionEquality().hash(_weekdays), hour, minute);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HabitReminderImplCopyWith<_$HabitReminderImpl> get copyWith =>
      __$$HabitReminderImplCopyWithImpl<_$HabitReminderImpl>(this, _$identity);
}

abstract class _HabitReminder extends HabitReminder {
  const factory _HabitReminder(
      {final bool enabled,
      final List<int> weekdays,
      final int hour,
      final int minute}) = _$HabitReminderImpl;
  const _HabitReminder._() : super._();

  @override
  bool get enabled;
  @override
  List<int> get weekdays;
  @override
  int get hour;
  @override
  int get minute;
  @override
  @JsonKey(ignore: true)
  _$$HabitReminderImplCopyWith<_$HabitReminderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
