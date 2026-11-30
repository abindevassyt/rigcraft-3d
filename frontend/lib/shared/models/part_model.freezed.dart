// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'part_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DimensionsMm _$DimensionsMmFromJson(Map<String, dynamic> json) {
  return _DimensionsMm.fromJson(json);
}

/// @nodoc
mixin _$DimensionsMm {
  double get length => throw _privateConstructorUsedError;
  double get width => throw _privateConstructorUsedError;
  double get height => throw _privateConstructorUsedError;

  /// Serializes this DimensionsMm to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DimensionsMm
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DimensionsMmCopyWith<DimensionsMm> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DimensionsMmCopyWith<$Res> {
  factory $DimensionsMmCopyWith(
          DimensionsMm value, $Res Function(DimensionsMm) then) =
      _$DimensionsMmCopyWithImpl<$Res, DimensionsMm>;
  @useResult
  $Res call({double length, double width, double height});
}

/// @nodoc
class _$DimensionsMmCopyWithImpl<$Res, $Val extends DimensionsMm>
    implements $DimensionsMmCopyWith<$Res> {
  _$DimensionsMmCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DimensionsMm
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? length = null,
    Object? width = null,
    Object? height = null,
  }) {
    return _then(_value.copyWith(
      length: null == length
          ? _value.length
          : length // ignore: cast_nullable_to_non_nullable
              as double,
      width: null == width
          ? _value.width
          : width // ignore: cast_nullable_to_non_nullable
              as double,
      height: null == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DimensionsMmImplCopyWith<$Res>
    implements $DimensionsMmCopyWith<$Res> {
  factory _$$DimensionsMmImplCopyWith(
          _$DimensionsMmImpl value, $Res Function(_$DimensionsMmImpl) then) =
      __$$DimensionsMmImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({double length, double width, double height});
}

/// @nodoc
class __$$DimensionsMmImplCopyWithImpl<$Res>
    extends _$DimensionsMmCopyWithImpl<$Res, _$DimensionsMmImpl>
    implements _$$DimensionsMmImplCopyWith<$Res> {
  __$$DimensionsMmImplCopyWithImpl(
      _$DimensionsMmImpl _value, $Res Function(_$DimensionsMmImpl) _then)
      : super(_value, _then);

  /// Create a copy of DimensionsMm
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? length = null,
    Object? width = null,
    Object? height = null,
  }) {
    return _then(_$DimensionsMmImpl(
      length: null == length
          ? _value.length
          : length // ignore: cast_nullable_to_non_nullable
              as double,
      width: null == width
          ? _value.width
          : width // ignore: cast_nullable_to_non_nullable
              as double,
      height: null == height
          ? _value.height
          : height // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DimensionsMmImpl implements _DimensionsMm {
  const _$DimensionsMmImpl(
      {this.length = 0.0, this.width = 0.0, this.height = 0.0});

  factory _$DimensionsMmImpl.fromJson(Map<String, dynamic> json) =>
      _$$DimensionsMmImplFromJson(json);

  @override
  @JsonKey()
  final double length;
  @override
  @JsonKey()
  final double width;
  @override
  @JsonKey()
  final double height;

  @override
  String toString() {
    return 'DimensionsMm(length: $length, width: $width, height: $height)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DimensionsMmImpl &&
            (identical(other.length, length) || other.length == length) &&
            (identical(other.width, width) || other.width == width) &&
            (identical(other.height, height) || other.height == height));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, length, width, height);

  /// Create a copy of DimensionsMm
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DimensionsMmImplCopyWith<_$DimensionsMmImpl> get copyWith =>
      __$$DimensionsMmImplCopyWithImpl<_$DimensionsMmImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DimensionsMmImplToJson(
      this,
    );
  }
}

abstract class _DimensionsMm implements DimensionsMm {
  const factory _DimensionsMm(
      {final double length,
      final double width,
      final double height}) = _$DimensionsMmImpl;

  factory _DimensionsMm.fromJson(Map<String, dynamic> json) =
      _$DimensionsMmImpl.fromJson;

  @override
  double get length;
  @override
  double get width;
  @override
  double get height;

  /// Create a copy of DimensionsMm
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DimensionsMmImplCopyWith<_$DimensionsMmImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PartModel _$PartModelFromJson(Map<String, dynamic> json) {
  return _PartModel.fromJson(json);
}

/// @nodoc
mixin _$PartModel {
  String get id => throw _privateConstructorUsedError;
  PartCategory get category => throw _privateConstructorUsedError;
  String get brand => throw _privateConstructorUsedError;
  @JsonKey(name: 'model_name')
  String get modelName => throw _privateConstructorUsedError;
  @JsonKey(name: 'release_year')
  int get releaseYear => throw _privateConstructorUsedError;
  double get msrp => throw _privateConstructorUsedError;
  @JsonKey(name: 'dimensions_mm')
  DimensionsMm get dimensionsMm => throw _privateConstructorUsedError;
  @JsonKey(name: 'weight_g')
  int get weightG => throw _privateConstructorUsedError;
  @JsonKey(name: 'tdp_watts')
  int get tdpWatts => throw _privateConstructorUsedError;
  String get color => throw _privateConstructorUsedError;
  @JsonKey(name: 'model_3d_url')
  String? get model3dUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_hero_3d')
  bool get isHero3d => throw _privateConstructorUsedError;
  @JsonKey(name: 'image_url')
  String? get imageUrl => throw _privateConstructorUsedError;
  Map<String, dynamic> get specs => throw _privateConstructorUsedError;

  /// Serializes this PartModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PartModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PartModelCopyWith<PartModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PartModelCopyWith<$Res> {
  factory $PartModelCopyWith(PartModel value, $Res Function(PartModel) then) =
      _$PartModelCopyWithImpl<$Res, PartModel>;
  @useResult
  $Res call(
      {String id,
      PartCategory category,
      String brand,
      @JsonKey(name: 'model_name') String modelName,
      @JsonKey(name: 'release_year') int releaseYear,
      double msrp,
      @JsonKey(name: 'dimensions_mm') DimensionsMm dimensionsMm,
      @JsonKey(name: 'weight_g') int weightG,
      @JsonKey(name: 'tdp_watts') int tdpWatts,
      String color,
      @JsonKey(name: 'model_3d_url') String? model3dUrl,
      @JsonKey(name: 'is_hero_3d') bool isHero3d,
      @JsonKey(name: 'image_url') String? imageUrl,
      Map<String, dynamic> specs});

  $DimensionsMmCopyWith<$Res> get dimensionsMm;
}

/// @nodoc
class _$PartModelCopyWithImpl<$Res, $Val extends PartModel>
    implements $PartModelCopyWith<$Res> {
  _$PartModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PartModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? brand = null,
    Object? modelName = null,
    Object? releaseYear = null,
    Object? msrp = null,
    Object? dimensionsMm = null,
    Object? weightG = null,
    Object? tdpWatts = null,
    Object? color = null,
    Object? model3dUrl = freezed,
    Object? isHero3d = null,
    Object? imageUrl = freezed,
    Object? specs = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as PartCategory,
      brand: null == brand
          ? _value.brand
          : brand // ignore: cast_nullable_to_non_nullable
              as String,
      modelName: null == modelName
          ? _value.modelName
          : modelName // ignore: cast_nullable_to_non_nullable
              as String,
      releaseYear: null == releaseYear
          ? _value.releaseYear
          : releaseYear // ignore: cast_nullable_to_non_nullable
              as int,
      msrp: null == msrp
          ? _value.msrp
          : msrp // ignore: cast_nullable_to_non_nullable
              as double,
      dimensionsMm: null == dimensionsMm
          ? _value.dimensionsMm
          : dimensionsMm // ignore: cast_nullable_to_non_nullable
              as DimensionsMm,
      weightG: null == weightG
          ? _value.weightG
          : weightG // ignore: cast_nullable_to_non_nullable
              as int,
      tdpWatts: null == tdpWatts
          ? _value.tdpWatts
          : tdpWatts // ignore: cast_nullable_to_non_nullable
              as int,
      color: null == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      model3dUrl: freezed == model3dUrl
          ? _value.model3dUrl
          : model3dUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isHero3d: null == isHero3d
          ? _value.isHero3d
          : isHero3d // ignore: cast_nullable_to_non_nullable
              as bool,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      specs: null == specs
          ? _value.specs
          : specs // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ) as $Val);
  }

  /// Create a copy of PartModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DimensionsMmCopyWith<$Res> get dimensionsMm {
    return $DimensionsMmCopyWith<$Res>(_value.dimensionsMm, (value) {
      return _then(_value.copyWith(dimensionsMm: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$PartModelImplCopyWith<$Res>
    implements $PartModelCopyWith<$Res> {
  factory _$$PartModelImplCopyWith(
          _$PartModelImpl value, $Res Function(_$PartModelImpl) then) =
      __$$PartModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      PartCategory category,
      String brand,
      @JsonKey(name: 'model_name') String modelName,
      @JsonKey(name: 'release_year') int releaseYear,
      double msrp,
      @JsonKey(name: 'dimensions_mm') DimensionsMm dimensionsMm,
      @JsonKey(name: 'weight_g') int weightG,
      @JsonKey(name: 'tdp_watts') int tdpWatts,
      String color,
      @JsonKey(name: 'model_3d_url') String? model3dUrl,
      @JsonKey(name: 'is_hero_3d') bool isHero3d,
      @JsonKey(name: 'image_url') String? imageUrl,
      Map<String, dynamic> specs});

  @override
  $DimensionsMmCopyWith<$Res> get dimensionsMm;
}

/// @nodoc
class __$$PartModelImplCopyWithImpl<$Res>
    extends _$PartModelCopyWithImpl<$Res, _$PartModelImpl>
    implements _$$PartModelImplCopyWith<$Res> {
  __$$PartModelImplCopyWithImpl(
      _$PartModelImpl _value, $Res Function(_$PartModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of PartModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? category = null,
    Object? brand = null,
    Object? modelName = null,
    Object? releaseYear = null,
    Object? msrp = null,
    Object? dimensionsMm = null,
    Object? weightG = null,
    Object? tdpWatts = null,
    Object? color = null,
    Object? model3dUrl = freezed,
    Object? isHero3d = null,
    Object? imageUrl = freezed,
    Object? specs = null,
  }) {
    return _then(_$PartModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as PartCategory,
      brand: null == brand
          ? _value.brand
          : brand // ignore: cast_nullable_to_non_nullable
              as String,
      modelName: null == modelName
          ? _value.modelName
          : modelName // ignore: cast_nullable_to_non_nullable
              as String,
      releaseYear: null == releaseYear
          ? _value.releaseYear
          : releaseYear // ignore: cast_nullable_to_non_nullable
              as int,
      msrp: null == msrp
          ? _value.msrp
          : msrp // ignore: cast_nullable_to_non_nullable
              as double,
      dimensionsMm: null == dimensionsMm
          ? _value.dimensionsMm
          : dimensionsMm // ignore: cast_nullable_to_non_nullable
              as DimensionsMm,
      weightG: null == weightG
          ? _value.weightG
          : weightG // ignore: cast_nullable_to_non_nullable
              as int,
      tdpWatts: null == tdpWatts
          ? _value.tdpWatts
          : tdpWatts // ignore: cast_nullable_to_non_nullable
              as int,
      color: null == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
      model3dUrl: freezed == model3dUrl
          ? _value.model3dUrl
          : model3dUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      isHero3d: null == isHero3d
          ? _value.isHero3d
          : isHero3d // ignore: cast_nullable_to_non_nullable
              as bool,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      specs: null == specs
          ? _value._specs
          : specs // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PartModelImpl implements _PartModel {
  const _$PartModelImpl(
      {required this.id,
      required this.category,
      required this.brand,
      @JsonKey(name: 'model_name') required this.modelName,
      @JsonKey(name: 'release_year') required this.releaseYear,
      required this.msrp,
      @JsonKey(name: 'dimensions_mm') required this.dimensionsMm,
      @JsonKey(name: 'weight_g') this.weightG = 0,
      @JsonKey(name: 'tdp_watts') this.tdpWatts = 0,
      this.color = 'Black',
      @JsonKey(name: 'model_3d_url') this.model3dUrl,
      @JsonKey(name: 'is_hero_3d') this.isHero3d = false,
      @JsonKey(name: 'image_url') this.imageUrl,
      final Map<String, dynamic> specs = const <String, dynamic>{}})
      : _specs = specs;

  factory _$PartModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$PartModelImplFromJson(json);

  @override
  final String id;
  @override
  final PartCategory category;
  @override
  final String brand;
  @override
  @JsonKey(name: 'model_name')
  final String modelName;
  @override
  @JsonKey(name: 'release_year')
  final int releaseYear;
  @override
  final double msrp;
  @override
  @JsonKey(name: 'dimensions_mm')
  final DimensionsMm dimensionsMm;
  @override
  @JsonKey(name: 'weight_g')
  final int weightG;
  @override
  @JsonKey(name: 'tdp_watts')
  final int tdpWatts;
  @override
  @JsonKey()
  final String color;
  @override
  @JsonKey(name: 'model_3d_url')
  final String? model3dUrl;
  @override
  @JsonKey(name: 'is_hero_3d')
  final bool isHero3d;
  @override
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final Map<String, dynamic> _specs;
  @override
  @JsonKey()
  Map<String, dynamic> get specs {
    if (_specs is EqualUnmodifiableMapView) return _specs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_specs);
  }

  @override
  String toString() {
    return 'PartModel(id: $id, category: $category, brand: $brand, modelName: $modelName, releaseYear: $releaseYear, msrp: $msrp, dimensionsMm: $dimensionsMm, weightG: $weightG, tdpWatts: $tdpWatts, color: $color, model3dUrl: $model3dUrl, isHero3d: $isHero3d, imageUrl: $imageUrl, specs: $specs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PartModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.brand, brand) || other.brand == brand) &&
            (identical(other.modelName, modelName) ||
                other.modelName == modelName) &&
            (identical(other.releaseYear, releaseYear) ||
                other.releaseYear == releaseYear) &&
            (identical(other.msrp, msrp) || other.msrp == msrp) &&
            (identical(other.dimensionsMm, dimensionsMm) ||
                other.dimensionsMm == dimensionsMm) &&
            (identical(other.weightG, weightG) || other.weightG == weightG) &&
            (identical(other.tdpWatts, tdpWatts) ||
                other.tdpWatts == tdpWatts) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.model3dUrl, model3dUrl) ||
                other.model3dUrl == model3dUrl) &&
            (identical(other.isHero3d, isHero3d) ||
                other.isHero3d == isHero3d) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl) &&
            const DeepCollectionEquality().equals(other._specs, _specs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      category,
      brand,
      modelName,
      releaseYear,
      msrp,
      dimensionsMm,
      weightG,
      tdpWatts,
      color,
      model3dUrl,
      isHero3d,
      imageUrl,
      const DeepCollectionEquality().hash(_specs));

  /// Create a copy of PartModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PartModelImplCopyWith<_$PartModelImpl> get copyWith =>
      __$$PartModelImplCopyWithImpl<_$PartModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PartModelImplToJson(
      this,
    );
  }
}

abstract class _PartModel implements PartModel {
  const factory _PartModel(
      {required final String id,
      required final PartCategory category,
      required final String brand,
      @JsonKey(name: 'model_name') required final String modelName,
      @JsonKey(name: 'release_year') required final int releaseYear,
      required final double msrp,
      @JsonKey(name: 'dimensions_mm') required final DimensionsMm dimensionsMm,
      @JsonKey(name: 'weight_g') final int weightG,
      @JsonKey(name: 'tdp_watts') final int tdpWatts,
      final String color,
      @JsonKey(name: 'model_3d_url') final String? model3dUrl,
      @JsonKey(name: 'is_hero_3d') final bool isHero3d,
      @JsonKey(name: 'image_url') final String? imageUrl,
      final Map<String, dynamic> specs}) = _$PartModelImpl;

  factory _PartModel.fromJson(Map<String, dynamic> json) =
      _$PartModelImpl.fromJson;

  @override
  String get id;
  @override
  PartCategory get category;
  @override
  String get brand;
  @override
  @JsonKey(name: 'model_name')
  String get modelName;
  @override
  @JsonKey(name: 'release_year')
  int get releaseYear;
  @override
  double get msrp;
  @override
  @JsonKey(name: 'dimensions_mm')
  DimensionsMm get dimensionsMm;
  @override
  @JsonKey(name: 'weight_g')
  int get weightG;
  @override
  @JsonKey(name: 'tdp_watts')
  int get tdpWatts;
  @override
  String get color;
  @override
  @JsonKey(name: 'model_3d_url')
  String? get model3dUrl;
  @override
  @JsonKey(name: 'is_hero_3d')
  bool get isHero3d;
  @override
  @JsonKey(name: 'image_url')
  String? get imageUrl;
  @override
  Map<String, dynamic> get specs;

  /// Create a copy of PartModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PartModelImplCopyWith<_$PartModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
