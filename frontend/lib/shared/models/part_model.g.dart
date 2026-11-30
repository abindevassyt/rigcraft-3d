// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'part_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DimensionsMmImpl _$$DimensionsMmImplFromJson(Map<String, dynamic> json) =>
    _$DimensionsMmImpl(
      length: (json['length'] as num?)?.toDouble() ?? 0.0,
      width: (json['width'] as num?)?.toDouble() ?? 0.0,
      height: (json['height'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$$DimensionsMmImplToJson(_$DimensionsMmImpl instance) =>
    <String, dynamic>{
      'length': instance.length,
      'width': instance.width,
      'height': instance.height,
    };

_$PartModelImpl _$$PartModelImplFromJson(Map<String, dynamic> json) =>
    _$PartModelImpl(
      id: json['id'] as String,
      category: $enumDecode(_$PartCategoryEnumMap, json['category']),
      brand: json['brand'] as String,
      modelName: json['model_name'] as String,
      releaseYear: (json['release_year'] as num).toInt(),
      msrp: (json['msrp'] as num).toDouble(),
      dimensionsMm:
          DimensionsMm.fromJson(json['dimensions_mm'] as Map<String, dynamic>),
      weightG: (json['weight_g'] as num?)?.toInt() ?? 0,
      tdpWatts: (json['tdp_watts'] as num?)?.toInt() ?? 0,
      color: json['color'] as String? ?? 'Black',
      model3dUrl: json['model_3d_url'] as String?,
      isHero3d: json['is_hero_3d'] as bool? ?? false,
      imageUrl: json['image_url'] as String?,
      specs:
          json['specs'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );

Map<String, dynamic> _$$PartModelImplToJson(_$PartModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': _$PartCategoryEnumMap[instance.category]!,
      'brand': instance.brand,
      'model_name': instance.modelName,
      'release_year': instance.releaseYear,
      'msrp': instance.msrp,
      'dimensions_mm': instance.dimensionsMm,
      'weight_g': instance.weightG,
      'tdp_watts': instance.tdpWatts,
      'color': instance.color,
      'model_3d_url': instance.model3dUrl,
      'is_hero_3d': instance.isHero3d,
      'image_url': instance.imageUrl,
      'specs': instance.specs,
    };

const _$PartCategoryEnumMap = {
  PartCategory.cpu: 'CPU',
  PartCategory.motherboard: 'Motherboard',
  PartCategory.cooler: 'Cooler',
  PartCategory.ram: 'RAM',
  PartCategory.gpu: 'GPU',
  PartCategory.storage: 'Storage',
  PartCategory.psu: 'PSU',
  PartCategory.pcCase: 'Case',
  PartCategory.fan: 'Fan',
  PartCategory.monitor: 'Monitor',
  PartCategory.keyboard: 'Keyboard',
  PartCategory.mouse: 'Mouse',
  PartCategory.headphones: 'Headphones',
  PartCategory.speakers: 'Speakers',
  PartCategory.webcam: 'Webcam',
  PartCategory.ups: 'UPS',
};
