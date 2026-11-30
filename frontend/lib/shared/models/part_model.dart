import 'package:freezed_annotation/freezed_annotation.dart';

part 'part_model.freezed.dart';
part 'part_model.g.dart';

enum PartCategory {
  @JsonValue('CPU')
  cpu,
  @JsonValue('Motherboard')
  motherboard,
  @JsonValue('Cooler')
  cooler,
  @JsonValue('RAM')
  ram,
  @JsonValue('GPU')
  gpu,
  @JsonValue('Storage')
  storage,
  @JsonValue('PSU')
  psu,
  @JsonValue('Case')
  pcCase,
  @JsonValue('Fan')
  fan,
  @JsonValue('Monitor')
  monitor,
  @JsonValue('Keyboard')
  keyboard,
  @JsonValue('Mouse')
  mouse,
  @JsonValue('Headphones')
  headphones,
  @JsonValue('Speakers')
  speakers,
  @JsonValue('Webcam')
  webcam,
  @JsonValue('UPS')
  ups,
  @JsonValue('OS')
  os,
  @JsonValue('Mousepad')
  mousepad,
  @JsonValue('Microphone')
  microphone,
  @JsonValue('Monitor Arm')
  monitorArm,
}

@freezed
class DimensionsMm with _$DimensionsMm {
  const factory DimensionsMm({
    @Default(0.0) double length,
    @Default(0.0) double width,
    @Default(0.0) double height,
  }) = _DimensionsMm;

  factory DimensionsMm.fromJson(Map<String, dynamic> json) =>
      _$DimensionsMmFromJson(json);
}

@freezed
class PartModel with _$PartModel {
  const factory PartModel({
    required String id,
    required PartCategory category,
    required String brand,
    @JsonKey(name: 'model_name') required String modelName,
    @JsonKey(name: 'release_year') required int releaseYear,
    required double msrp,
    @JsonKey(name: 'dimensions_mm') required DimensionsMm dimensionsMm,
    @JsonKey(name: 'weight_g') @Default(0) int weightG,
    @JsonKey(name: 'tdp_watts') @Default(0) int tdpWatts,
    @Default('Black') String color,
    @JsonKey(name: 'model_3d_url') String? model3dUrl,
    @JsonKey(name: 'is_hero_3d') @Default(false) bool isHero3d,
    @JsonKey(name: 'image_url') String? imageUrl,
    @Default(<String, dynamic>{}) Map<String, dynamic> specs,
  }) = _PartModel;

  factory PartModel.fromJson(Map<String, dynamic> json) =>
      _$PartModelFromJson(json);
}
