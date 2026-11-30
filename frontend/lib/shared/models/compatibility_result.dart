import 'package:freezed_annotation/freezed_annotation.dart';

part 'compatibility_result.freezed.dart';
part 'compatibility_result.g.dart';

enum CompatibilityStatus {
  @JsonValue('VALID')
  valid,
  @JsonValue('WARNING')
  warning,
  @JsonValue('ERROR')
  error,
}

@freezed
class CompatibilityIssue with _$CompatibilityIssue {
  const factory CompatibilityIssue({
    required String code,
    required String severity,
    required String message,
    @JsonKey(name: 'part_ids') @Default(<String>[]) List<String> partIds,
  }) = _CompatibilityIssue;

  factory CompatibilityIssue.fromJson(Map<String, dynamic> json) =>
      _$CompatibilityIssueFromJson(json);
}

@freezed
class CompatibilityResult with _$CompatibilityResult {
  const factory CompatibilityResult({
    required CompatibilityStatus status,
    @Default(<CompatibilityIssue>[]) List<CompatibilityIssue> errors,
    @Default(<CompatibilityIssue>[]) List<CompatibilityIssue> warnings,
    @JsonKey(name: 'collision_part_ids')
    @Default(<String>[])
    List<String> collisionPartIds,
    @JsonKey(name: 'estimated_wattage') @Default(0) int estimatedWattage,
    @JsonKey(name: 'recommended_psu_wattage')
    @Default(0)
    int recommendedPsuWattage,
    @JsonKey(name: 'total_system_plus_monitor_watts')
    @Default(0)
    int totalSystemPlusMonitorWatts,
    @JsonKey(name: 'headroom_percent') @Default(25) int headroomPercent,
  }) = _CompatibilityResult;

  factory CompatibilityResult.fromJson(Map<String, dynamic> json) =>
      _$CompatibilityResultFromJson(json);
}
