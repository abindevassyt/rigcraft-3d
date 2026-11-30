import '../../../core/network/api_client.dart';
import '../../ai_mode/domain/ai_models.dart';

class CatalogPartDto {
  const CatalogPartDto({
    required this.id,
    required this.category,
    required this.brand,
    required this.modelName,
    required this.releaseYear,
    required this.bestPrice,
    required this.tdpWatts,
    required this.color,
    required this.dimensionsMm,
    this.model3dUrl,
    this.isHero3d = false,
    this.specs = const <String, dynamic>{},
  });

  final String id;
  final String category;
  final String brand;
  final String modelName;
  final int releaseYear;
  final double bestPrice;
  final int tdpWatts;
  final String color;
  final Map<String, double> dimensionsMm;
  final String? model3dUrl;
  final bool isHero3d;
  final Map<String, dynamic> specs;

  factory CatalogPartDto.fromJson(Map<String, dynamic> json) {
    final dimsRaw = json['dimensions_mm'] as Map<String, dynamic>? ?? const {};
    return CatalogPartDto(
      id: json['id'] as String,
      category: json['category'] as String,
      brand: json['brand'] as String,
      modelName: json['model_name'] as String,
      releaseYear: (json['release_year'] as num?)?.toInt() ?? 2024,
      bestPrice: (json['best_price'] as num?)?.toDouble() ??
          (json['msrp'] as num?)?.toDouble() ??
          0.0,
      tdpWatts: (json['tdp_watts'] as num?)?.toInt() ?? 0,
      color: json['color'] as String? ?? 'Black',
      dimensionsMm: dimsRaw.map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      model3dUrl: json['model_3d_url'] as String?,
      isHero3d: json['is_hero_3d'] as bool? ?? false,
      specs: json['specs'] as Map<String, dynamic>? ?? const {},
    );
  }

  AIReasoningPart toReasoningPart() {
    return AIReasoningPart(
      partId: id,
      category: category,
      brand: brand,
      modelName: modelName,
      price: bestPrice,
      tdpWatts: tdpWatts,
      color: color,
      dimensionsMm: dimensionsMm,
      model3dUrl: model3dUrl,
      isHero3d: isHero3d,
      specs: specs,
      reasoning: 'Manually selected in Workbench',
      anchorSlot: '',
    );
  }
}

class ValidationSummaryDto {
  const ValidationSummaryDto({
    required this.status,
    required this.estimatedWattage,
    required this.recommendedPsuWattage,
    required this.totalPrice,
    required this.errors,
    required this.warnings,
    required this.collisionPartIds,
  });

  final String status;
  final int estimatedWattage;
  final int recommendedPsuWattage;
  final double totalPrice;
  final List<String> errors;
  final List<String> warnings;
  final List<String> collisionPartIds;

  factory ValidationSummaryDto.fromJson(Map<String, dynamic> json) {
    final compat = json['compatibility'] as Map<String, dynamic>? ?? const {};
    final errs = (compat['errors'] as List<dynamic>? ?? const [])
        .map((e) => (e as Map<String, dynamic>)['message'] as String? ?? '')
        .where((m) => m.isNotEmpty)
        .toList();
    final warns = (compat['warnings'] as List<dynamic>? ?? const [])
        .map((e) => (e as Map<String, dynamic>)['message'] as String? ?? '')
        .where((m) => m.isNotEmpty)
        .toList();
    final collisions =
        (compat['collision_part_ids'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();

    return ValidationSummaryDto(
      status: compat['status'] as String? ?? 'VALID',
      estimatedWattage: (json['estimated_wattage'] as num?)?.toInt() ?? 0,
      recommendedPsuWattage:
          (json['recommended_psu_wattage'] as num?)?.toInt() ?? 0,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
      errors: errs,
      warnings: warns,
      collisionPartIds: collisions,
    );
  }
}

class CatalogRepository {
  CatalogRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<CatalogPartDto>> fetchParts({
    String? category,
    String query = '',
    String? sortBy,
    String sortOrder = 'asc',
    double? maxPrice,
  }) async {
    final params = <String, dynamic>{
      'page_size': 50,
      if (category != null) 'category': category,
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (sortBy != null) 'sort_by': sortBy,
      if (sortBy != null) 'sort_order': sortOrder,
      if (maxPrice != null) 'max_price': maxPrice,
    };
    final resp = await _apiClient.dio.get<Map<String, dynamic>>(
      '/parts',
      queryParameters: params,
    );
    final items = resp.data?['items'] as List<dynamic>? ?? const [];
    return items
        .map((e) => CatalogPartDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> compareParts(List<String> partIds) async {
    final resp = await _apiClient.dio.get<Map<String, dynamic>>(
      '/parts/compare',
      queryParameters: {'ids': partIds},
    );
    return resp.data ?? const {};
  }

  Future<ValidationSummaryDto> validateBuild(List<String> partIds) async {
    final resp = await _apiClient.dio.post<Map<String, dynamic>>(
      '/builds/validate',
      data: {'part_ids': partIds, 'headroom_buffer': 0.25, 'strict_mode': true},
    );
    return ValidationSummaryDto.fromJson(resp.data ?? const {});
  }
}
