// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'habit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Habit {
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  int get colorSelected => throw _privateConstructorUsedError;
  int get iconSelected => throw _privateConstructorUsedError;
  int get goalPerWeek => throw _privateConstructorUsedError;
  List<DateTime> get completedDates => throw _privateConstructorUsedError;
  HabitReminder get reminder => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $HabitCopyWith<Habit> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HabitCopyWith<$Res> {
  factory $HabitCopyWith(Habit value, $Res Function(Habit) then) =
      _$HabitCopyWithImpl<$Res, Habit>;
  @useResult
  $Res call(
      {String name,
      String description,
      int colorSelected,
      int iconSelected,
      int goalPerWeek,
      List<DateTime> completedDates,
      HabitReminder reminder});

  $HabitReminderCopyWith<$Res> get reminder;
}

/// @nodoc
class _$HabitCopyWithImpl<$Res, $Val extends Habit>
    implements $HabitCopyWith<$Res> {
  _$HabitCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? description = null,
    Object? colorSelected = null,
    Object? iconSelected = null,
    Object? goalPerWeek = null,
    Object? completedDates = null,
    Object? reminder = null,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      colorSelected: null == colorSelected
          ? _value.colorSelected
          : colorSelected // ignore: cast_nullable_to_non_nullable
              as int,
      iconSelected: null == iconSelected
          ? _value.iconSelected
          : iconSelected // ignore: cast_nullable_to_non_nullable
              as int,
      goalPerWeek: null == goalPerWeek
          ? _value.goalPerWeek
          : goalPerWeek // ignore: cast_nullable_to_non_nullable
              as int,
      completedDates: null == completedDates
          ? _value.completedDates
          : completedDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      reminder: null == reminder
          ? _value.reminder
          : reminder // ignore: cast_nullable_to_non_nullable
              as HabitReminder,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $HabitReminderCopyWith<$Res> get reminder {
    return $HabitReminderCopyWith<$Res>(_value.reminder, (value) {
      return _then(_value.copyWith(reminder: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$HabitImplCopyWith<$Res> implements $HabitCopyWith<$Res> {
  factory _$$HabitImplCopyWith(
          _$HabitImpl value, $Res Function(_$HabitImpl) then) =
      __$$HabitImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      String description,
      int colorSelected,
      int iconSelected,
      int goalPerWeek,
      List<DateTime> completedDates,
      HabitReminder reminder});

  @override
  $HabitReminderCopyWith<$Res> get reminder;
}

/// @nodoc
class __$$HabitImplCopyWithImpl<$Res>
    extends _$HabitCopyWithImpl<$Res, _$HabitImpl>
    implements _$$HabitImplCopyWith<$Res> {
  __$$HabitImplCopyWithImpl(
      _$HabitImpl _value, $Res Function(_$HabitImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? description = null,
    Object? colorSelected = null,
    Object? iconSelected = null,
    Object? goalPerWeek = null,
    Object? completedDates = null,
    Object? reminder = null,
  }) {
    return _then(_$HabitImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      colorSelected: null == colorSelected
          ? _value.colorSelected
          : colorSelected // ignore: cast_nullable_to_non_nullable
              as int,
      iconSelected: null == iconSelected
          ? _value.iconSelected
          : iconSelected // ignore: cast_nullable_to_non_nullable
              as int,
      goalPerWeek: null == goalPerWeek
          ? _value.goalPerWeek
          : goalPerWeek // ignore: cast_nullable_to_non_nullable
              as int,
      completedDates: null == completedDates
          ? _value._completedDates
          : completedDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      reminder: null == reminder
          ? _value.reminder
          : reminder // ignore: cast_nullable_to_non_nullable
              as HabitReminder,
    ));
  }
}

/// @nodoc

class _$HabitImpl extends _Habit {
  const _$HabitImpl(
      {this.name = '',
      this.description = '',
      this.colorSelected = 0,
      this.iconSelected = 0,
      this.goalPerWeek = 1,
      final List<DateTime> completedDates = const <DateTime>[],
      this.reminder = const HabitReminder()})
      : _completedDates = completedDates,
        super._();

  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String description;
  @override
  @JsonKey()
  final int colorSelected;
  @override
  @JsonKey()
  final int iconSelected;
  @override
  @JsonKey()
  final int goalPerWeek;
  final List<DateTime> _completedDates;
  @override
  @JsonKey()
  List<DateTime> get completedDates {
    if (_completedDates is EqualUnmodifiableListView) return _completedDates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_completedDates);
  }

  @override
  @JsonKey()
  final HabitReminder reminder;

  @override
  String toString() {
    return 'Habit(name: $name, description: $description, colorSelected: $colorSelected, iconSelected: $iconSelected, goalPerWeek: $goalPerWeek, completedDates: $completedDates, reminder: $reminder)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HabitImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.colorSelected, colorSelected) ||
                other.colorSelected == colorSelected) &&
            (identical(other.iconSelected, iconSelected) ||
                other.iconSelected == iconSelected) &&
            (identical(other.goalPerWeek, goalPerWeek) ||
                other.goalPerWeek == goalPerWeek) &&
            const DeepCollectionEquality()
                .equals(other._completedDates, _completedDates) &&
            (identical(other.reminder, reminder) ||
                other.reminder == reminder));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      name,
      description,
      colorSelected,
      iconSelected,
      goalPerWeek,
      const DeepCollectionEquality().hash(_completedDates),
      reminder);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$HabitImplCopyWith<_$HabitImpl> get copyWith =>
      __$$HabitImplCopyWithImpl<_$HabitImpl>(this, _$identity);
}

abstract class _Habit extends Habit {
  const factory _Habit(
      {final String name,
      final String description,
      final int colorSelected,
      final int iconSelected,
      final int goalPerWeek,
      final List<DateTime> completedDates,
      final HabitReminder reminder}) = _$HabitImpl;
  const _Habit._() : super._();

  @override
  String get name;
  @override
  String get description;
  @override
  int get colorSelected;
  @override
  int get iconSelected;
  @override
  int get goalPerWeek;
  @override
  List<DateTime> get completedDates;
  @override
  HabitReminder get reminder;
  @override
  @JsonKey(ignore: true)
  _$$HabitImplCopyWith<_$HabitImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
