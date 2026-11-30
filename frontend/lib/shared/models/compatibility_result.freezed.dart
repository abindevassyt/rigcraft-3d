// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'compatibility_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CompatibilityIssue _$CompatibilityIssueFromJson(Map<String, dynamic> json) {
  return _CompatibilityIssue.fromJson(json);
}

/// @nodoc
mixin _$CompatibilityIssue {
  String get code => throw _privateConstructorUsedError;
  String get severity => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  @JsonKey(name: 'part_ids')
  List<String> get partIds => throw _privateConstructorUsedError;

  /// Serializes this CompatibilityIssue to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CompatibilityIssue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CompatibilityIssueCopyWith<CompatibilityIssue> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CompatibilityIssueCopyWith<$Res> {
  factory $CompatibilityIssueCopyWith(
          CompatibilityIssue value, $Res Function(CompatibilityIssue) then) =
      _$CompatibilityIssueCopyWithImpl<$Res, CompatibilityIssue>;
  @useResult
  $Res call(
      {String code,
      String severity,
      String message,
      @JsonKey(name: 'part_ids') List<String> partIds});
}

/// @nodoc
class _$CompatibilityIssueCopyWithImpl<$Res, $Val extends CompatibilityIssue>
    implements $CompatibilityIssueCopyWith<$Res> {
  _$CompatibilityIssueCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CompatibilityIssue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? severity = null,
    Object? message = null,
    Object? partIds = null,
  }) {
    return _then(_value.copyWith(
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      severity: null == severity
          ? _value.severity
          : severity // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      partIds: null == partIds
          ? _value.partIds
          : partIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CompatibilityIssueImplCopyWith<$Res>
    implements $CompatibilityIssueCopyWith<$Res> {
  factory _$$CompatibilityIssueImplCopyWith(_$CompatibilityIssueImpl value,
          $Res Function(_$CompatibilityIssueImpl) then) =
      __$$CompatibilityIssueImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String code,
      String severity,
      String message,
      @JsonKey(name: 'part_ids') List<String> partIds});
}

/// @nodoc
class __$$CompatibilityIssueImplCopyWithImpl<$Res>
    extends _$CompatibilityIssueCopyWithImpl<$Res, _$CompatibilityIssueImpl>
    implements _$$CompatibilityIssueImplCopyWith<$Res> {
  __$$CompatibilityIssueImplCopyWithImpl(_$CompatibilityIssueImpl _value,
      $Res Function(_$CompatibilityIssueImpl) _then)
      : super(_value, _then);

  /// Create a copy of CompatibilityIssue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? code = null,
    Object? severity = null,
    Object? message = null,
    Object? partIds = null,
  }) {
    return _then(_$CompatibilityIssueImpl(
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      severity: null == severity
          ? _value.severity
          : severity // ignore: cast_nullable_to_non_nullable
              as String,
      message: null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
      partIds: null == partIds
          ? _value._partIds
          : partIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CompatibilityIssueImpl implements _CompatibilityIssue {
  const _$CompatibilityIssueImpl(
      {required this.code,
      required this.severity,
      required this.message,
      @JsonKey(name: 'part_ids') final List<String> partIds = const <String>[]})
      : _partIds = partIds;

  factory _$CompatibilityIssueImpl.fromJson(Map<String, dynamic> json) =>
      _$$CompatibilityIssueImplFromJson(json);

  @override
  final String code;
  @override
  final String severity;
  @override
  final String message;
  final List<String> _partIds;
  @override
  @JsonKey(name: 'part_ids')
  List<String> get partIds {
    if (_partIds is EqualUnmodifiableListView) return _partIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_partIds);
  }

  @override
  String toString() {
    return 'CompatibilityIssue(code: $code, severity: $severity, message: $message, partIds: $partIds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CompatibilityIssueImpl &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.severity, severity) ||
                other.severity == severity) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other._partIds, _partIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, code, severity, message,
      const DeepCollectionEquality().hash(_partIds));

  /// Create a copy of CompatibilityIssue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CompatibilityIssueImplCopyWith<_$CompatibilityIssueImpl> get copyWith =>
      __$$CompatibilityIssueImplCopyWithImpl<_$CompatibilityIssueImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CompatibilityIssueImplToJson(
      this,
    );
  }
}

abstract class _CompatibilityIssue implements CompatibilityIssue {
  const factory _CompatibilityIssue(
          {required final String code,
          required final String severity,
          required final String message,
          @JsonKey(name: 'part_ids') final List<String> partIds}) =
      _$CompatibilityIssueImpl;

  factory _CompatibilityIssue.fromJson(Map<String, dynamic> json) =
      _$CompatibilityIssueImpl.fromJson;

  @override
  String get code;
  @override
  String get severity;
  @override
  String get message;
  @override
  @JsonKey(name: 'part_ids')
  List<String> get partIds;

  /// Create a copy of CompatibilityIssue
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CompatibilityIssueImplCopyWith<_$CompatibilityIssueImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CompatibilityResult _$CompatibilityResultFromJson(Map<String, dynamic> json) {
  return _CompatibilityResult.fromJson(json);
}

/// @nodoc
mixin _$CompatibilityResult {
  CompatibilityStatus get status => throw _privateConstructorUsedError;
  List<CompatibilityIssue> get errors => throw _privateConstructorUsedError;
  List<CompatibilityIssue> get warnings => throw _privateConstructorUsedError;
  @JsonKey(name: 'collision_part_ids')
  List<String> get collisionPartIds => throw _privateConstructorUsedError;
  @JsonKey(name: 'estimated_wattage')
  int get estimatedWattage => throw _privateConstructorUsedError;
  @JsonKey(name: 'recommended_psu_wattage')
  int get recommendedPsuWattage => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_system_plus_monitor_watts')
  int get totalSystemPlusMonitorWatts => throw _privateConstructorUsedError;
  @JsonKey(name: 'headroom_percent')
  int get headroomPercent => throw _privateConstructorUsedError;

  /// Serializes this CompatibilityResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CompatibilityResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CompatibilityResultCopyWith<CompatibilityResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CompatibilityResultCopyWith<$Res> {
  factory $CompatibilityResultCopyWith(
          CompatibilityResult value, $Res Function(CompatibilityResult) then) =
      _$CompatibilityResultCopyWithImpl<$Res, CompatibilityResult>;
  @useResult
  $Res call(
      {CompatibilityStatus status,
      List<CompatibilityIssue> errors,
      List<CompatibilityIssue> warnings,
      @JsonKey(name: 'collision_part_ids') List<String> collisionPartIds,
      @JsonKey(name: 'estimated_wattage') int estimatedWattage,
      @JsonKey(name: 'recommended_psu_wattage') int recommendedPsuWattage,
      @JsonKey(name: 'total_system_plus_monitor_watts')
      int totalSystemPlusMonitorWatts,
      @JsonKey(name: 'headroom_percent') int headroomPercent});
}

/// @nodoc
class _$CompatibilityResultCopyWithImpl<$Res, $Val extends CompatibilityResult>
    implements $CompatibilityResultCopyWith<$Res> {
  _$CompatibilityResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CompatibilityResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? errors = null,
    Object? warnings = null,
    Object? collisionPartIds = null,
    Object? estimatedWattage = null,
    Object? recommendedPsuWattage = null,
    Object? totalSystemPlusMonitorWatts = null,
    Object? headroomPercent = null,
  }) {
    return _then(_value.copyWith(
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CompatibilityStatus,
      errors: null == errors
          ? _value.errors
          : errors // ignore: cast_nullable_to_non_nullable
              as List<CompatibilityIssue>,
      warnings: null == warnings
          ? _value.warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<CompatibilityIssue>,
      collisionPartIds: null == collisionPartIds
          ? _value.collisionPartIds
          : collisionPartIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      estimatedWattage: null == estimatedWattage
          ? _value.estimatedWattage
          : estimatedWattage // ignore: cast_nullable_to_non_nullable
              as int,
      recommendedPsuWattage: null == recommendedPsuWattage
          ? _value.recommendedPsuWattage
          : recommendedPsuWattage // ignore: cast_nullable_to_non_nullable
              as int,
      totalSystemPlusMonitorWatts: null == totalSystemPlusMonitorWatts
          ? _value.totalSystemPlusMonitorWatts
          : totalSystemPlusMonitorWatts // ignore: cast_nullable_to_non_nullable
              as int,
      headroomPercent: null == headroomPercent
          ? _value.headroomPercent
          : headroomPercent // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CompatibilityResultImplCopyWith<$Res>
    implements $CompatibilityResultCopyWith<$Res> {
  factory _$$CompatibilityResultImplCopyWith(_$CompatibilityResultImpl value,
          $Res Function(_$CompatibilityResultImpl) then) =
      __$$CompatibilityResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {CompatibilityStatus status,
      List<CompatibilityIssue> errors,
      List<CompatibilityIssue> warnings,
      @JsonKey(name: 'collision_part_ids') List<String> collisionPartIds,
      @JsonKey(name: 'estimated_wattage') int estimatedWattage,
      @JsonKey(name: 'recommended_psu_wattage') int recommendedPsuWattage,
      @JsonKey(name: 'total_system_plus_monitor_watts')
      int totalSystemPlusMonitorWatts,
      @JsonKey(name: 'headroom_percent') int headroomPercent});
}

/// @nodoc
class __$$CompatibilityResultImplCopyWithImpl<$Res>
    extends _$CompatibilityResultCopyWithImpl<$Res, _$CompatibilityResultImpl>
    implements _$$CompatibilityResultImplCopyWith<$Res> {
  __$$CompatibilityResultImplCopyWithImpl(_$CompatibilityResultImpl _value,
      $Res Function(_$CompatibilityResultImpl) _then)
      : super(_value, _then);

  /// Create a copy of CompatibilityResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
    Object? errors = null,
    Object? warnings = null,
    Object? collisionPartIds = null,
    Object? estimatedWattage = null,
    Object? recommendedPsuWattage = null,
    Object? totalSystemPlusMonitorWatts = null,
    Object? headroomPercent = null,
  }) {
    return _then(_$CompatibilityResultImpl(
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as CompatibilityStatus,
      errors: null == errors
          ? _value._errors
          : errors // ignore: cast_nullable_to_non_nullable
              as List<CompatibilityIssue>,
      warnings: null == warnings
          ? _value._warnings
          : warnings // ignore: cast_nullable_to_non_nullable
              as List<CompatibilityIssue>,
      collisionPartIds: null == collisionPartIds
          ? _value._collisionPartIds
          : collisionPartIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      estimatedWattage: null == estimatedWattage
          ? _value.estimatedWattage
          : estimatedWattage // ignore: cast_nullable_to_non_nullable
              as int,
      recommendedPsuWattage: null == recommendedPsuWattage
          ? _value.recommendedPsuWattage
          : recommendedPsuWattage // ignore: cast_nullable_to_non_nullable
              as int,
      totalSystemPlusMonitorWatts: null == totalSystemPlusMonitorWatts
          ? _value.totalSystemPlusMonitorWatts
          : totalSystemPlusMonitorWatts // ignore: cast_nullable_to_non_nullable
              as int,
      headroomPercent: null == headroomPercent
          ? _value.headroomPercent
          : headroomPercent // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CompatibilityResultImpl implements _CompatibilityResult {
  const _$CompatibilityResultImpl(
      {required this.status,
      final List<CompatibilityIssue> errors = const <CompatibilityIssue>[],
      final List<CompatibilityIssue> warnings = const <CompatibilityIssue>[],
      @JsonKey(name: 'collision_part_ids')
      final List<String> collisionPartIds = const <String>[],
      @JsonKey(name: 'estimated_wattage') this.estimatedWattage = 0,
      @JsonKey(name: 'recommended_psu_wattage') this.recommendedPsuWattage = 0,
      @JsonKey(name: 'total_system_plus_monitor_watts')
      this.totalSystemPlusMonitorWatts = 0,
      @JsonKey(name: 'headroom_percent') this.headroomPercent = 25})
      : _errors = errors,
        _warnings = warnings,
        _collisionPartIds = collisionPartIds;

  factory _$CompatibilityResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$CompatibilityResultImplFromJson(json);

  @override
  final CompatibilityStatus status;
  final List<CompatibilityIssue> _errors;
  @override
  @JsonKey()
  List<CompatibilityIssue> get errors {
    if (_errors is EqualUnmodifiableListView) return _errors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_errors);
  }

  final List<CompatibilityIssue> _warnings;
  @override
  @JsonKey()
  List<CompatibilityIssue> get warnings {
    if (_warnings is EqualUnmodifiableListView) return _warnings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_warnings);
  }

  final List<String> _collisionPartIds;
  @override
  @JsonKey(name: 'collision_part_ids')
  List<String> get collisionPartIds {
    if (_collisionPartIds is EqualUnmodifiableListView)
      return _collisionPartIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_collisionPartIds);
  }

  @override
  @JsonKey(name: 'estimated_wattage')
  final int estimatedWattage;
  @override
  @JsonKey(name: 'recommended_psu_wattage')
  final int recommendedPsuWattage;
  @override
  @JsonKey(name: 'total_system_plus_monitor_watts')
  final int totalSystemPlusMonitorWatts;
  @override
  @JsonKey(name: 'headroom_percent')
  final int headroomPercent;

  @override
  String toString() {
    return 'CompatibilityResult(status: $status, errors: $errors, warnings: $warnings, collisionPartIds: $collisionPartIds, estimatedWattage: $estimatedWattage, recommendedPsuWattage: $recommendedPsuWattage, totalSystemPlusMonitorWatts: $totalSystemPlusMonitorWatts, headroomPercent: $headroomPercent)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CompatibilityResultImpl &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._errors, _errors) &&
            const DeepCollectionEquality().equals(other._warnings, _warnings) &&
            const DeepCollectionEquality()
                .equals(other._collisionPartIds, _collisionPartIds) &&
            (identical(other.estimatedWattage, estimatedWattage) ||
                other.estimatedWattage == estimatedWattage) &&
            (identical(other.recommendedPsuWattage, recommendedPsuWattage) ||
                other.recommendedPsuWattage == recommendedPsuWattage) &&
            (identical(other.totalSystemPlusMonitorWatts,
                    totalSystemPlusMonitorWatts) ||
                other.totalSystemPlusMonitorWatts ==
                    totalSystemPlusMonitorWatts) &&
            (identical(other.headroomPercent, headroomPercent) ||
                other.headroomPercent == headroomPercent));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      status,
      const DeepCollectionEquality().hash(_errors),
      const DeepCollectionEquality().hash(_warnings),
      const DeepCollectionEquality().hash(_collisionPartIds),
      estimatedWattage,
      recommendedPsuWattage,
      totalSystemPlusMonitorWatts,
      headroomPercent);

  /// Create a copy of CompatibilityResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CompatibilityResultImplCopyWith<_$CompatibilityResultImpl> get copyWith =>
      __$$CompatibilityResultImplCopyWithImpl<_$CompatibilityResultImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CompatibilityResultImplToJson(
      this,
    );
  }
}

abstract class _CompatibilityResult implements CompatibilityResult {
  const factory _CompatibilityResult(
      {required final CompatibilityStatus status,
      final List<CompatibilityIssue> errors,
      final List<CompatibilityIssue> warnings,
      @JsonKey(name: 'collision_part_ids') final List<String> collisionPartIds,
      @JsonKey(name: 'estimated_wattage') final int estimatedWattage,
      @JsonKey(name: 'recommended_psu_wattage') final int recommendedPsuWattage,
      @JsonKey(name: 'total_system_plus_monitor_watts')
      final int totalSystemPlusMonitorWatts,
      @JsonKey(name: 'headroom_percent')
      final int headroomPercent}) = _$CompatibilityResultImpl;

  factory _CompatibilityResult.fromJson(Map<String, dynamic> json) =
      _$CompatibilityResultImpl.fromJson;

  @override
  CompatibilityStatus get status;
  @override
  List<CompatibilityIssue> get errors;
  @override
  List<CompatibilityIssue> get warnings;
  @override
  @JsonKey(name: 'collision_part_ids')
  List<String> get collisionPartIds;
  @override
  @JsonKey(name: 'estimated_wattage')
  int get estimatedWattage;
  @override
  @JsonKey(name: 'recommended_psu_wattage')
  int get recommendedPsuWattage;
  @override
  @JsonKey(name: 'total_system_plus_monitor_watts')
  int get totalSystemPlusMonitorWatts;
  @override
  @JsonKey(name: 'headroom_percent')
  int get headroomPercent;

  /// Create a copy of CompatibilityResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CompatibilityResultImplCopyWith<_$CompatibilityResultImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
