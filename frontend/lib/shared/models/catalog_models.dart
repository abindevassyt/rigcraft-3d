import 'package:freezed_annotation/freezed_annotation.dart';

import 'compatibility_result.dart';
import 'part_model.dart';

part 'catalog_models.freezed.dart';
part 'catalog_models.g.dart';

@freezed
class PaginatedPartsResponse with _$PaginatedPartsResponse {
  const factory PaginatedPartsResponse({
    required List<PartModel> items,
    required int total,
    required int page,
    @JsonKey(name: 'page_size') required int pageSize,
    @JsonKey(name: 'total_pages') required int totalPages,
  }) = _PaginatedPartsResponse;

  factory PaginatedPartsResponse.fromJson(Map<String, dynamic> json) =>
      _$PaginatedPartsResponseFromJson(json);
}

@freezed
class ResolutionBottleneck with _$ResolutionBottleneck {
  const factory ResolutionBottleneck({
    required String resolution,
    @JsonKey(name: 'bottleneck_percent') required double bottleneckPercent,
    @JsonKey(name: 'limiting_component') required String limitingComponent,
    required String summary,
  }) = _ResolutionBottleneck;

  factory ResolutionBottleneck.fromJson(Map<String, dynamic> json) =>
      _$ResolutionBottleneckFromJson(json);
}

@freezed
class BottleneckReport with _$BottleneckReport {
  const factory BottleneckReport({
    @Default(<ResolutionBottleneck>[]) List<ResolutionBottleneck> resolutions,
  }) = _BottleneckReport;

  factory BottleneckReport.fromJson(Map<String, dynamic> json) =>
      _$BottleneckReportFromJson(json);
}

@freezed
class BuildValidateResponse with _$BuildValidateResponse {
  const factory BuildValidateResponse({
    required CompatibilityResult compatibility,
    @JsonKey(name: 'estimated_wattage') required int estimatedWattage,
    @JsonKey(name: 'recommended_psu_wattage')
    required int recommendedPsuWattage,
    @JsonKey(name: 'total_price') required double totalPrice,
    required BottleneckReport bottleneck,
    @JsonKey(name: 'missing_part_ids')
    @Default(<String>[])
    List<String> missingPartIds,
  }) = _BuildValidateResponse;

  factory BuildValidateResponse.fromJson(Map<String, dynamic> json) =>
      _$BuildValidateResponseFromJson(json);
}

@freezed
class CompareSpecRow with _$CompareSpecRow {
  const factory CompareSpecRow({
    required String attribute,
    required Map<String, dynamic> values,
  }) = _CompareSpecRow;

  factory CompareSpecRow.fromJson(Map<String, dynamic> json) =>
      _$CompareSpecRowFromJson(json);
}

@freezed
class PartCompareResponse with _$PartCompareResponse {
  const factory PartCompareResponse({
    required List<PartModel> parts,
    required List<CompareSpecRow> matrix,
  }) = _PartCompareResponse;

  factory PartCompareResponse.fromJson(Map<String, dynamic> json) =>
      _$PartCompareResponseFromJson(json);
}
