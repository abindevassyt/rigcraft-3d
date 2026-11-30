// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'compatibility_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CompatibilityIssueImpl _$$CompatibilityIssueImplFromJson(
        Map<String, dynamic> json) =>
    _$CompatibilityIssueImpl(
      code: json['code'] as String,
      severity: json['severity'] as String,
      message: json['message'] as String,
      partIds: (json['part_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$$CompatibilityIssueImplToJson(
        _$CompatibilityIssueImpl instance) =>
    <String, dynamic>{
      'code': instance.code,
      'severity': instance.severity,
      'message': instance.message,
      'part_ids': instance.partIds,
    };

_$CompatibilityResultImpl _$$CompatibilityResultImplFromJson(
        Map<String, dynamic> json) =>
    _$CompatibilityResultImpl(
      status: $enumDecode(_$CompatibilityStatusEnumMap, json['status']),
      errors: (json['errors'] as List<dynamic>?)
              ?.map(
                  (e) => CompatibilityIssue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CompatibilityIssue>[],
      warnings: (json['warnings'] as List<dynamic>?)
              ?.map(
                  (e) => CompatibilityIssue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <CompatibilityIssue>[],
      collisionPartIds: (json['collision_part_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      estimatedWattage: (json['estimated_wattage'] as num?)?.toInt() ?? 0,
      recommendedPsuWattage:
          (json['recommended_psu_wattage'] as num?)?.toInt() ?? 0,
      totalSystemPlusMonitorWatts:
          (json['total_system_plus_monitor_watts'] as num?)?.toInt() ?? 0,
      headroomPercent: (json['headroom_percent'] as num?)?.toInt() ?? 25,
    );

Map<String, dynamic> _$$CompatibilityResultImplToJson(
        _$CompatibilityResultImpl instance) =>
    <String, dynamic>{
      'status': _$CompatibilityStatusEnumMap[instance.status]!,
      'errors': instance.errors,
      'warnings': instance.warnings,
      'collision_part_ids': instance.collisionPartIds,
      'estimated_wattage': instance.estimatedWattage,
      'recommended_psu_wattage': instance.recommendedPsuWattage,
      'total_system_plus_monitor_watts': instance.totalSystemPlusMonitorWatts,
      'headroom_percent': instance.headroomPercent,
    };

const _$CompatibilityStatusEnumMap = {
  CompatibilityStatus.valid: 'VALID',
  CompatibilityStatus.warning: 'WARNING',
  CompatibilityStatus.error: 'ERROR',
};
