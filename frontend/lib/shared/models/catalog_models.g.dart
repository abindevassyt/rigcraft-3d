// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PaginatedPartsResponseImpl _$$PaginatedPartsResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$PaginatedPartsResponseImpl(
      items: (json['items'] as List<dynamic>)
          .map((e) => PartModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['page_size'] as num).toInt(),
      totalPages: (json['total_pages'] as num).toInt(),
    );

Map<String, dynamic> _$$PaginatedPartsResponseImplToJson(
        _$PaginatedPartsResponseImpl instance) =>
    <String, dynamic>{
      'items': instance.items,
      'total': instance.total,
      'page': instance.page,
      'page_size': instance.pageSize,
      'total_pages': instance.totalPages,
    };

_$ResolutionBottleneckImpl _$$ResolutionBottleneckImplFromJson(
        Map<String, dynamic> json) =>
    _$ResolutionBottleneckImpl(
      resolution: json['resolution'] as String,
      bottleneckPercent: (json['bottleneck_percent'] as num).toDouble(),
      limitingComponent: json['limiting_component'] as String,
      summary: json['summary'] as String,
    );

Map<String, dynamic> _$$ResolutionBottleneckImplToJson(
        _$ResolutionBottleneckImpl instance) =>
    <String, dynamic>{
      'resolution': instance.resolution,
      'bottleneck_percent': instance.bottleneckPercent,
      'limiting_component': instance.limitingComponent,
      'summary': instance.summary,
    };

_$BottleneckReportImpl _$$BottleneckReportImplFromJson(
        Map<String, dynamic> json) =>
    _$BottleneckReportImpl(
      resolutions: (json['resolutions'] as List<dynamic>?)
              ?.map((e) =>
                  ResolutionBottleneck.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ResolutionBottleneck>[],
    );

Map<String, dynamic> _$$BottleneckReportImplToJson(
        _$BottleneckReportImpl instance) =>
    <String, dynamic>{
      'resolutions': instance.resolutions,
    };

_$BuildValidateResponseImpl _$$BuildValidateResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$BuildValidateResponseImpl(
      compatibility: CompatibilityResult.fromJson(
          json['compatibility'] as Map<String, dynamic>),
      estimatedWattage: (json['estimated_wattage'] as num).toInt(),
      recommendedPsuWattage: (json['recommended_psu_wattage'] as num).toInt(),
      totalPrice: (json['total_price'] as num).toDouble(),
      bottleneck:
          BottleneckReport.fromJson(json['bottleneck'] as Map<String, dynamic>),
      missingPartIds: (json['missing_part_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$$BuildValidateResponseImplToJson(
        _$BuildValidateResponseImpl instance) =>
    <String, dynamic>{
      'compatibility': instance.compatibility,
      'estimated_wattage': instance.estimatedWattage,
      'recommended_psu_wattage': instance.recommendedPsuWattage,
      'total_price': instance.totalPrice,
      'bottleneck': instance.bottleneck,
      'missing_part_ids': instance.missingPartIds,
    };

_$CompareSpecRowImpl _$$CompareSpecRowImplFromJson(Map<String, dynamic> json) =>
    _$CompareSpecRowImpl(
      attribute: json['attribute'] as String,
      values: json['values'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$$CompareSpecRowImplToJson(
        _$CompareSpecRowImpl instance) =>
    <String, dynamic>{
      'attribute': instance.attribute,
      'values': instance.values,
    };

_$PartCompareResponseImpl _$$PartCompareResponseImplFromJson(
        Map<String, dynamic> json) =>
    _$PartCompareResponseImpl(
      parts: (json['parts'] as List<dynamic>)
          .map((e) => PartModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      matrix: (json['matrix'] as List<dynamic>)
          .map((e) => CompareSpecRow.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$PartCompareResponseImplToJson(
        _$PartCompareResponseImpl instance) =>
    <String, dynamic>{
      'parts': instance.parts,
      'matrix': instance.matrix,
    };
