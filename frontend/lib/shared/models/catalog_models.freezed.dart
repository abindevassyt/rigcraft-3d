// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PaginatedPartsResponse _$PaginatedPartsResponseFromJson(
    Map<String, dynamic> json) {
  return _PaginatedPartsResponse.fromJson(json);
}

/// @nodoc
mixin _$PaginatedPartsResponse {
  List<PartModel> get items => throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;
  int get page => throw _privateConstructorUsedError;
  @JsonKey(name: 'page_size')
  int get pageSize => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_pages')
  int get totalPages => throw _privateConstructorUsedError;

  /// Serializes this PaginatedPartsResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PaginatedPartsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PaginatedPartsResponseCopyWith<PaginatedPartsResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PaginatedPartsResponseCopyWith<$Res> {
  factory $PaginatedPartsResponseCopyWith(PaginatedPartsResponse value,
          $Res Function(PaginatedPartsResponse) then) =
      _$PaginatedPartsResponseCopyWithImpl<$Res, PaginatedPartsResponse>;
  @useResult
  $Res call(
      {List<PartModel> items,
      int total,
      int page,
      @JsonKey(name: 'page_size') int pageSize,
      @JsonKey(name: 'total_pages') int totalPages});
}

/// @nodoc
class _$PaginatedPartsResponseCopyWithImpl<$Res,
        $Val extends PaginatedPartsResponse>
    implements $PaginatedPartsResponseCopyWith<$Res> {
  _$PaginatedPartsResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PaginatedPartsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? total = null,
    Object? page = null,
    Object? pageSize = null,
    Object? totalPages = null,
  }) {
    return _then(_value.copyWith(
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<PartModel>,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      page: null == page
          ? _value.page
          : page // ignore: cast_nullable_to_non_nullable
              as int,
      pageSize: null == pageSize
          ? _value.pageSize
          : pageSize // ignore: cast_nullable_to_non_nullable
              as int,
      totalPages: null == totalPages
          ? _value.totalPages
          : totalPages // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PaginatedPartsResponseImplCopyWith<$Res>
    implements $PaginatedPartsResponseCopyWith<$Res> {
  factory _$$PaginatedPartsResponseImplCopyWith(
          _$PaginatedPartsResponseImpl value,
          $Res Function(_$PaginatedPartsResponseImpl) then) =
      __$$PaginatedPartsResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<PartModel> items,
      int total,
      int page,
      @JsonKey(name: 'page_size') int pageSize,
      @JsonKey(name: 'total_pages') int totalPages});
}

/// @nodoc
class __$$PaginatedPartsResponseImplCopyWithImpl<$Res>
    extends _$PaginatedPartsResponseCopyWithImpl<$Res,
        _$PaginatedPartsResponseImpl>
    implements _$$PaginatedPartsResponseImplCopyWith<$Res> {
  __$$PaginatedPartsResponseImplCopyWithImpl(
      _$PaginatedPartsResponseImpl _value,
      $Res Function(_$PaginatedPartsResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of PaginatedPartsResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? items = null,
    Object? total = null,
    Object? page = null,
    Object? pageSize = null,
    Object? totalPages = null,
  }) {
    return _then(_$PaginatedPartsResponseImpl(
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<PartModel>,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      page: null == page
          ? _value.page
          : page // ignore: cast_nullable_to_non_nullable
              as int,
      pageSize: null == pageSize
          ? _value.pageSize
          : pageSize // ignore: cast_nullable_to_non_nullable
              as int,
      totalPages: null == totalPages
          ? _value.totalPages
          : totalPages // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PaginatedPartsResponseImpl implements _PaginatedPartsResponse {
  const _$PaginatedPartsResponseImpl(
      {required final List<PartModel> items,
      required this.total,
      required this.page,
      @JsonKey(name: 'page_size') required this.pageSize,
      @JsonKey(name: 'total_pages') required this.totalPages})
      : _items = items;

  factory _$PaginatedPartsResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$PaginatedPartsResponseImplFromJson(json);

  final List<PartModel> _items;
  @override
  List<PartModel> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final int total;
  @override
  final int page;
  @override
  @JsonKey(name: 'page_size')
  final int pageSize;
  @override
  @JsonKey(name: 'total_pages')
  final int totalPages;

  @override
  String toString() {
    return 'PaginatedPartsResponse(items: $items, total: $total, page: $page, pageSize: $pageSize, totalPages: $totalPages)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PaginatedPartsResponseImpl &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.pageSize, pageSize) ||
                other.pageSize == pageSize) &&
            (identical(other.totalPages, totalPages) ||
                other.totalPages == totalPages));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_items),
      total,
      page,
      pageSize,
      totalPages);

  /// Create a copy of PaginatedPartsResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PaginatedPartsResponseImplCopyWith<_$PaginatedPartsResponseImpl>
      get copyWith => __$$PaginatedPartsResponseImplCopyWithImpl<
          _$PaginatedPartsResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PaginatedPartsResponseImplToJson(
      this,
    );
  }
}

abstract class _PaginatedPartsResponse implements PaginatedPartsResponse {
  const factory _PaginatedPartsResponse(
          {required final List<PartModel> items,
          required final int total,
          required final int page,
          @JsonKey(name: 'page_size') required final int pageSize,
          @JsonKey(name: 'total_pages') required final int totalPages}) =
      _$PaginatedPartsResponseImpl;

  factory _PaginatedPartsResponse.fromJson(Map<String, dynamic> json) =
      _$PaginatedPartsResponseImpl.fromJson;

  @override
  List<PartModel> get items;
  @override
  int get total;
  @override
  int get page;
  @override
  @JsonKey(name: 'page_size')
  int get pageSize;
  @override
  @JsonKey(name: 'total_pages')
  int get totalPages;

  /// Create a copy of PaginatedPartsResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PaginatedPartsResponseImplCopyWith<_$PaginatedPartsResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

ResolutionBottleneck _$ResolutionBottleneckFromJson(Map<String, dynamic> json) {
  return _ResolutionBottleneck.fromJson(json);
}

/// @nodoc
mixin _$ResolutionBottleneck {
  String get resolution => throw _privateConstructorUsedError;
  @JsonKey(name: 'bottleneck_percent')
  double get bottleneckPercent => throw _privateConstructorUsedError;
  @JsonKey(name: 'limiting_component')
  String get limitingComponent => throw _privateConstructorUsedError;
  String get summary => throw _privateConstructorUsedError;

  /// Serializes this ResolutionBottleneck to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ResolutionBottleneck
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ResolutionBottleneckCopyWith<ResolutionBottleneck> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ResolutionBottleneckCopyWith<$Res> {
  factory $ResolutionBottleneckCopyWith(ResolutionBottleneck value,
          $Res Function(ResolutionBottleneck) then) =
      _$ResolutionBottleneckCopyWithImpl<$Res, ResolutionBottleneck>;
  @useResult
  $Res call(
      {String resolution,
      @JsonKey(name: 'bottleneck_percent') double bottleneckPercent,
      @JsonKey(name: 'limiting_component') String limitingComponent,
      String summary});
}

/// @nodoc
class _$ResolutionBottleneckCopyWithImpl<$Res,
        $Val extends ResolutionBottleneck>
    implements $ResolutionBottleneckCopyWith<$Res> {
  _$ResolutionBottleneckCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ResolutionBottleneck
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resolution = null,
    Object? bottleneckPercent = null,
    Object? limitingComponent = null,
    Object? summary = null,
  }) {
    return _then(_value.copyWith(
      resolution: null == resolution
          ? _value.resolution
          : resolution // ignore: cast_nullable_to_non_nullable
              as String,
      bottleneckPercent: null == bottleneckPercent
          ? _value.bottleneckPercent
          : bottleneckPercent // ignore: cast_nullable_to_non_nullable
              as double,
      limitingComponent: null == limitingComponent
          ? _value.limitingComponent
          : limitingComponent // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ResolutionBottleneckImplCopyWith<$Res>
    implements $ResolutionBottleneckCopyWith<$Res> {
  factory _$$ResolutionBottleneckImplCopyWith(_$ResolutionBottleneckImpl value,
          $Res Function(_$ResolutionBottleneckImpl) then) =
      __$$ResolutionBottleneckImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String resolution,
      @JsonKey(name: 'bottleneck_percent') double bottleneckPercent,
      @JsonKey(name: 'limiting_component') String limitingComponent,
      String summary});
}

/// @nodoc
class __$$ResolutionBottleneckImplCopyWithImpl<$Res>
    extends _$ResolutionBottleneckCopyWithImpl<$Res, _$ResolutionBottleneckImpl>
    implements _$$ResolutionBottleneckImplCopyWith<$Res> {
  __$$ResolutionBottleneckImplCopyWithImpl(_$ResolutionBottleneckImpl _value,
      $Res Function(_$ResolutionBottleneckImpl) _then)
      : super(_value, _then);

  /// Create a copy of ResolutionBottleneck
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resolution = null,
    Object? bottleneckPercent = null,
    Object? limitingComponent = null,
    Object? summary = null,
  }) {
    return _then(_$ResolutionBottleneckImpl(
      resolution: null == resolution
          ? _value.resolution
          : resolution // ignore: cast_nullable_to_non_nullable
              as String,
      bottleneckPercent: null == bottleneckPercent
          ? _value.bottleneckPercent
          : bottleneckPercent // ignore: cast_nullable_to_non_nullable
              as double,
      limitingComponent: null == limitingComponent
          ? _value.limitingComponent
          : limitingComponent // ignore: cast_nullable_to_non_nullable
              as String,
      summary: null == summary
          ? _value.summary
          : summary // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ResolutionBottleneckImpl implements _ResolutionBottleneck {
  const _$ResolutionBottleneckImpl(
      {required this.resolution,
      @JsonKey(name: 'bottleneck_percent') required this.bottleneckPercent,
      @JsonKey(name: 'limiting_component') required this.limitingComponent,
      required this.summary});

  factory _$ResolutionBottleneckImpl.fromJson(Map<String, dynamic> json) =>
      _$$ResolutionBottleneckImplFromJson(json);

  @override
  final String resolution;
  @override
  @JsonKey(name: 'bottleneck_percent')
  final double bottleneckPercent;
  @override
  @JsonKey(name: 'limiting_component')
  final String limitingComponent;
  @override
  final String summary;

  @override
  String toString() {
    return 'ResolutionBottleneck(resolution: $resolution, bottleneckPercent: $bottleneckPercent, limitingComponent: $limitingComponent, summary: $summary)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ResolutionBottleneckImpl &&
            (identical(other.resolution, resolution) ||
                other.resolution == resolution) &&
            (identical(other.bottleneckPercent, bottleneckPercent) ||
                other.bottleneckPercent == bottleneckPercent) &&
            (identical(other.limitingComponent, limitingComponent) ||
                other.limitingComponent == limitingComponent) &&
            (identical(other.summary, summary) || other.summary == summary));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, resolution, bottleneckPercent, limitingComponent, summary);

  /// Create a copy of ResolutionBottleneck
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ResolutionBottleneckImplCopyWith<_$ResolutionBottleneckImpl>
      get copyWith =>
          __$$ResolutionBottleneckImplCopyWithImpl<_$ResolutionBottleneckImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ResolutionBottleneckImplToJson(
      this,
    );
  }
}

abstract class _ResolutionBottleneck implements ResolutionBottleneck {
  const factory _ResolutionBottleneck(
      {required final String resolution,
      @JsonKey(name: 'bottleneck_percent')
      required final double bottleneckPercent,
      @JsonKey(name: 'limiting_component')
      required final String limitingComponent,
      required final String summary}) = _$ResolutionBottleneckImpl;

  factory _ResolutionBottleneck.fromJson(Map<String, dynamic> json) =
      _$ResolutionBottleneckImpl.fromJson;

  @override
  String get resolution;
  @override
  @JsonKey(name: 'bottleneck_percent')
  double get bottleneckPercent;
  @override
  @JsonKey(name: 'limiting_component')
  String get limitingComponent;
  @override
  String get summary;

  /// Create a copy of ResolutionBottleneck
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ResolutionBottleneckImplCopyWith<_$ResolutionBottleneckImpl>
      get copyWith => throw _privateConstructorUsedError;
}

BottleneckReport _$BottleneckReportFromJson(Map<String, dynamic> json) {
  return _BottleneckReport.fromJson(json);
}

/// @nodoc
mixin _$BottleneckReport {
  List<ResolutionBottleneck> get resolutions =>
      throw _privateConstructorUsedError;

  /// Serializes this BottleneckReport to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BottleneckReport
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BottleneckReportCopyWith<BottleneckReport> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BottleneckReportCopyWith<$Res> {
  factory $BottleneckReportCopyWith(
          BottleneckReport value, $Res Function(BottleneckReport) then) =
      _$BottleneckReportCopyWithImpl<$Res, BottleneckReport>;
  @useResult
  $Res call({List<ResolutionBottleneck> resolutions});
}

/// @nodoc
class _$BottleneckReportCopyWithImpl<$Res, $Val extends BottleneckReport>
    implements $BottleneckReportCopyWith<$Res> {
  _$BottleneckReportCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BottleneckReport
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resolutions = null,
  }) {
    return _then(_value.copyWith(
      resolutions: null == resolutions
          ? _value.resolutions
          : resolutions // ignore: cast_nullable_to_non_nullable
              as List<ResolutionBottleneck>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$BottleneckReportImplCopyWith<$Res>
    implements $BottleneckReportCopyWith<$Res> {
  factory _$$BottleneckReportImplCopyWith(_$BottleneckReportImpl value,
          $Res Function(_$BottleneckReportImpl) then) =
      __$$BottleneckReportImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<ResolutionBottleneck> resolutions});
}

/// @nodoc
class __$$BottleneckReportImplCopyWithImpl<$Res>
    extends _$BottleneckReportCopyWithImpl<$Res, _$BottleneckReportImpl>
    implements _$$BottleneckReportImplCopyWith<$Res> {
  __$$BottleneckReportImplCopyWithImpl(_$BottleneckReportImpl _value,
      $Res Function(_$BottleneckReportImpl) _then)
      : super(_value, _then);

  /// Create a copy of BottleneckReport
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? resolutions = null,
  }) {
    return _then(_$BottleneckReportImpl(
      resolutions: null == resolutions
          ? _value._resolutions
          : resolutions // ignore: cast_nullable_to_non_nullable
              as List<ResolutionBottleneck>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BottleneckReportImpl implements _BottleneckReport {
  const _$BottleneckReportImpl(
      {final List<ResolutionBottleneck> resolutions =
          const <ResolutionBottleneck>[]})
      : _resolutions = resolutions;

  factory _$BottleneckReportImpl.fromJson(Map<String, dynamic> json) =>
      _$$BottleneckReportImplFromJson(json);

  final List<ResolutionBottleneck> _resolutions;
  @override
  @JsonKey()
  List<ResolutionBottleneck> get resolutions {
    if (_resolutions is EqualUnmodifiableListView) return _resolutions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_resolutions);
  }

  @override
  String toString() {
    return 'BottleneckReport(resolutions: $resolutions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BottleneckReportImpl &&
            const DeepCollectionEquality()
                .equals(other._resolutions, _resolutions));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_resolutions));

  /// Create a copy of BottleneckReport
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BottleneckReportImplCopyWith<_$BottleneckReportImpl> get copyWith =>
      __$$BottleneckReportImplCopyWithImpl<_$BottleneckReportImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BottleneckReportImplToJson(
      this,
    );
  }
}

abstract class _BottleneckReport implements BottleneckReport {
  const factory _BottleneckReport(
      {final List<ResolutionBottleneck> resolutions}) = _$BottleneckReportImpl;

  factory _BottleneckReport.fromJson(Map<String, dynamic> json) =
      _$BottleneckReportImpl.fromJson;

  @override
  List<ResolutionBottleneck> get resolutions;

  /// Create a copy of BottleneckReport
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BottleneckReportImplCopyWith<_$BottleneckReportImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

BuildValidateResponse _$BuildValidateResponseFromJson(
    Map<String, dynamic> json) {
  return _BuildValidateResponse.fromJson(json);
}

/// @nodoc
mixin _$BuildValidateResponse {
  CompatibilityResult get compatibility => throw _privateConstructorUsedError;
  @JsonKey(name: 'estimated_wattage')
  int get estimatedWattage => throw _privateConstructorUsedError;
  @JsonKey(name: 'recommended_psu_wattage')
  int get recommendedPsuWattage => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_price')
  double get totalPrice => throw _privateConstructorUsedError;
  BottleneckReport get bottleneck => throw _privateConstructorUsedError;
  @JsonKey(name: 'missing_part_ids')
  List<String> get missingPartIds => throw _privateConstructorUsedError;

  /// Serializes this BuildValidateResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BuildValidateResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BuildValidateResponseCopyWith<BuildValidateResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BuildValidateResponseCopyWith<$Res> {
  factory $BuildValidateResponseCopyWith(BuildValidateResponse value,
          $Res Function(BuildValidateResponse) then) =
      _$BuildValidateResponseCopyWithImpl<$Res, BuildValidateResponse>;
  @useResult
  $Res call(
      {CompatibilityResult compatibility,
      @JsonKey(name: 'estimated_wattage') int estimatedWattage,
      @JsonKey(name: 'recommended_psu_wattage') int recommendedPsuWattage,
      @JsonKey(name: 'total_price') double totalPrice,
      BottleneckReport bottleneck,
      @JsonKey(name: 'missing_part_ids') List<String> missingPartIds});

  $CompatibilityResultCopyWith<$Res> get compatibility;
  $BottleneckReportCopyWith<$Res> get bottleneck;
}

/// @nodoc
class _$BuildValidateResponseCopyWithImpl<$Res,
        $Val extends BuildValidateResponse>
    implements $BuildValidateResponseCopyWith<$Res> {
  _$BuildValidateResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BuildValidateResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? compatibility = null,
    Object? estimatedWattage = null,
    Object? recommendedPsuWattage = null,
    Object? totalPrice = null,
    Object? bottleneck = null,
    Object? missingPartIds = null,
  }) {
    return _then(_value.copyWith(
      compatibility: null == compatibility
          ? _value.compatibility
          : compatibility // ignore: cast_nullable_to_non_nullable
              as CompatibilityResult,
      estimatedWattage: null == estimatedWattage
          ? _value.estimatedWattage
          : estimatedWattage // ignore: cast_nullable_to_non_nullable
              as int,
      recommendedPsuWattage: null == recommendedPsuWattage
          ? _value.recommendedPsuWattage
          : recommendedPsuWattage // ignore: cast_nullable_to_non_nullable
              as int,
      totalPrice: null == totalPrice
          ? _value.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as double,
      bottleneck: null == bottleneck
          ? _value.bottleneck
          : bottleneck // ignore: cast_nullable_to_non_nullable
              as BottleneckReport,
      missingPartIds: null == missingPartIds
          ? _value.missingPartIds
          : missingPartIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }

  /// Create a copy of BuildValidateResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CompatibilityResultCopyWith<$Res> get compatibility {
    return $CompatibilityResultCopyWith<$Res>(_value.compatibility, (value) {
      return _then(_value.copyWith(compatibility: value) as $Val);
    });
  }

  /// Create a copy of BuildValidateResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BottleneckReportCopyWith<$Res> get bottleneck {
    return $BottleneckReportCopyWith<$Res>(_value.bottleneck, (value) {
      return _then(_value.copyWith(bottleneck: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BuildValidateResponseImplCopyWith<$Res>
    implements $BuildValidateResponseCopyWith<$Res> {
  factory _$$BuildValidateResponseImplCopyWith(
          _$BuildValidateResponseImpl value,
          $Res Function(_$BuildValidateResponseImpl) then) =
      __$$BuildValidateResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {CompatibilityResult compatibility,
      @JsonKey(name: 'estimated_wattage') int estimatedWattage,
      @JsonKey(name: 'recommended_psu_wattage') int recommendedPsuWattage,
      @JsonKey(name: 'total_price') double totalPrice,
      BottleneckReport bottleneck,
      @JsonKey(name: 'missing_part_ids') List<String> missingPartIds});

  @override
  $CompatibilityResultCopyWith<$Res> get compatibility;
  @override
  $BottleneckReportCopyWith<$Res> get bottleneck;
}

/// @nodoc
class __$$BuildValidateResponseImplCopyWithImpl<$Res>
    extends _$BuildValidateResponseCopyWithImpl<$Res,
        _$BuildValidateResponseImpl>
    implements _$$BuildValidateResponseImplCopyWith<$Res> {
  __$$BuildValidateResponseImplCopyWithImpl(_$BuildValidateResponseImpl _value,
      $Res Function(_$BuildValidateResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of BuildValidateResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? compatibility = null,
    Object? estimatedWattage = null,
    Object? recommendedPsuWattage = null,
    Object? totalPrice = null,
    Object? bottleneck = null,
    Object? missingPartIds = null,
  }) {
    return _then(_$BuildValidateResponseImpl(
      compatibility: null == compatibility
          ? _value.compatibility
          : compatibility // ignore: cast_nullable_to_non_nullable
              as CompatibilityResult,
      estimatedWattage: null == estimatedWattage
          ? _value.estimatedWattage
          : estimatedWattage // ignore: cast_nullable_to_non_nullable
              as int,
      recommendedPsuWattage: null == recommendedPsuWattage
          ? _value.recommendedPsuWattage
          : recommendedPsuWattage // ignore: cast_nullable_to_non_nullable
              as int,
      totalPrice: null == totalPrice
          ? _value.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as double,
      bottleneck: null == bottleneck
          ? _value.bottleneck
          : bottleneck // ignore: cast_nullable_to_non_nullable
              as BottleneckReport,
      missingPartIds: null == missingPartIds
          ? _value._missingPartIds
          : missingPartIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$BuildValidateResponseImpl implements _BuildValidateResponse {
  const _$BuildValidateResponseImpl(
      {required this.compatibility,
      @JsonKey(name: 'estimated_wattage') required this.estimatedWattage,
      @JsonKey(name: 'recommended_psu_wattage')
      required this.recommendedPsuWattage,
      @JsonKey(name: 'total_price') required this.totalPrice,
      required this.bottleneck,
      @JsonKey(name: 'missing_part_ids')
      final List<String> missingPartIds = const <String>[]})
      : _missingPartIds = missingPartIds;

  factory _$BuildValidateResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$BuildValidateResponseImplFromJson(json);

  @override
  final CompatibilityResult compatibility;
  @override
  @JsonKey(name: 'estimated_wattage')
  final int estimatedWattage;
  @override
  @JsonKey(name: 'recommended_psu_wattage')
  final int recommendedPsuWattage;
  @override
  @JsonKey(name: 'total_price')
  final double totalPrice;
  @override
  final BottleneckReport bottleneck;
  final List<String> _missingPartIds;
  @override
  @JsonKey(name: 'missing_part_ids')
  List<String> get missingPartIds {
    if (_missingPartIds is EqualUnmodifiableListView) return _missingPartIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_missingPartIds);
  }

  @override
  String toString() {
    return 'BuildValidateResponse(compatibility: $compatibility, estimatedWattage: $estimatedWattage, recommendedPsuWattage: $recommendedPsuWattage, totalPrice: $totalPrice, bottleneck: $bottleneck, missingPartIds: $missingPartIds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BuildValidateResponseImpl &&
            (identical(other.compatibility, compatibility) ||
                other.compatibility == compatibility) &&
            (identical(other.estimatedWattage, estimatedWattage) ||
                other.estimatedWattage == estimatedWattage) &&
            (identical(other.recommendedPsuWattage, recommendedPsuWattage) ||
                other.recommendedPsuWattage == recommendedPsuWattage) &&
            (identical(other.totalPrice, totalPrice) ||
                other.totalPrice == totalPrice) &&
            (identical(other.bottleneck, bottleneck) ||
                other.bottleneck == bottleneck) &&
            const DeepCollectionEquality()
                .equals(other._missingPartIds, _missingPartIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      compatibility,
      estimatedWattage,
      recommendedPsuWattage,
      totalPrice,
      bottleneck,
      const DeepCollectionEquality().hash(_missingPartIds));

  /// Create a copy of BuildValidateResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BuildValidateResponseImplCopyWith<_$BuildValidateResponseImpl>
      get copyWith => __$$BuildValidateResponseImplCopyWithImpl<
          _$BuildValidateResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BuildValidateResponseImplToJson(
      this,
    );
  }
}

abstract class _BuildValidateResponse implements BuildValidateResponse {
  const factory _BuildValidateResponse(
      {required final CompatibilityResult compatibility,
      @JsonKey(name: 'estimated_wattage') required final int estimatedWattage,
      @JsonKey(name: 'recommended_psu_wattage')
      required final int recommendedPsuWattage,
      @JsonKey(name: 'total_price') required final double totalPrice,
      required final BottleneckReport bottleneck,
      @JsonKey(name: 'missing_part_ids')
      final List<String> missingPartIds}) = _$BuildValidateResponseImpl;

  factory _BuildValidateResponse.fromJson(Map<String, dynamic> json) =
      _$BuildValidateResponseImpl.fromJson;

  @override
  CompatibilityResult get compatibility;
  @override
  @JsonKey(name: 'estimated_wattage')
  int get estimatedWattage;
  @override
  @JsonKey(name: 'recommended_psu_wattage')
  int get recommendedPsuWattage;
  @override
  @JsonKey(name: 'total_price')
  double get totalPrice;
  @override
  BottleneckReport get bottleneck;
  @override
  @JsonKey(name: 'missing_part_ids')
  List<String> get missingPartIds;

  /// Create a copy of BuildValidateResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BuildValidateResponseImplCopyWith<_$BuildValidateResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

CompareSpecRow _$CompareSpecRowFromJson(Map<String, dynamic> json) {
  return _CompareSpecRow.fromJson(json);
}

/// @nodoc
mixin _$CompareSpecRow {
  String get attribute => throw _privateConstructorUsedError;
  Map<String, dynamic> get values => throw _privateConstructorUsedError;

  /// Serializes this CompareSpecRow to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CompareSpecRow
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CompareSpecRowCopyWith<CompareSpecRow> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CompareSpecRowCopyWith<$Res> {
  factory $CompareSpecRowCopyWith(
          CompareSpecRow value, $Res Function(CompareSpecRow) then) =
      _$CompareSpecRowCopyWithImpl<$Res, CompareSpecRow>;
  @useResult
  $Res call({String attribute, Map<String, dynamic> values});
}

/// @nodoc
class _$CompareSpecRowCopyWithImpl<$Res, $Val extends CompareSpecRow>
    implements $CompareSpecRowCopyWith<$Res> {
  _$CompareSpecRowCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CompareSpecRow
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attribute = null,
    Object? values = null,
  }) {
    return _then(_value.copyWith(
      attribute: null == attribute
          ? _value.attribute
          : attribute // ignore: cast_nullable_to_non_nullable
              as String,
      values: null == values
          ? _value.values
          : values // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CompareSpecRowImplCopyWith<$Res>
    implements $CompareSpecRowCopyWith<$Res> {
  factory _$$CompareSpecRowImplCopyWith(_$CompareSpecRowImpl value,
          $Res Function(_$CompareSpecRowImpl) then) =
      __$$CompareSpecRowImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String attribute, Map<String, dynamic> values});
}

/// @nodoc
class __$$CompareSpecRowImplCopyWithImpl<$Res>
    extends _$CompareSpecRowCopyWithImpl<$Res, _$CompareSpecRowImpl>
    implements _$$CompareSpecRowImplCopyWith<$Res> {
  __$$CompareSpecRowImplCopyWithImpl(
      _$CompareSpecRowImpl _value, $Res Function(_$CompareSpecRowImpl) _then)
      : super(_value, _then);

  /// Create a copy of CompareSpecRow
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? attribute = null,
    Object? values = null,
  }) {
    return _then(_$CompareSpecRowImpl(
      attribute: null == attribute
          ? _value.attribute
          : attribute // ignore: cast_nullable_to_non_nullable
              as String,
      values: null == values
          ? _value._values
          : values // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CompareSpecRowImpl implements _CompareSpecRow {
  const _$CompareSpecRowImpl(
      {required this.attribute, required final Map<String, dynamic> values})
      : _values = values;

  factory _$CompareSpecRowImpl.fromJson(Map<String, dynamic> json) =>
      _$$CompareSpecRowImplFromJson(json);

  @override
  final String attribute;
  final Map<String, dynamic> _values;
  @override
  Map<String, dynamic> get values {
    if (_values is EqualUnmodifiableMapView) return _values;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_values);
  }

  @override
  String toString() {
    return 'CompareSpecRow(attribute: $attribute, values: $values)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CompareSpecRowImpl &&
            (identical(other.attribute, attribute) ||
                other.attribute == attribute) &&
            const DeepCollectionEquality().equals(other._values, _values));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, attribute, const DeepCollectionEquality().hash(_values));

  /// Create a copy of CompareSpecRow
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CompareSpecRowImplCopyWith<_$CompareSpecRowImpl> get copyWith =>
      __$$CompareSpecRowImplCopyWithImpl<_$CompareSpecRowImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CompareSpecRowImplToJson(
      this,
    );
  }
}

abstract class _CompareSpecRow implements CompareSpecRow {
  const factory _CompareSpecRow(
      {required final String attribute,
      required final Map<String, dynamic> values}) = _$CompareSpecRowImpl;

  factory _CompareSpecRow.fromJson(Map<String, dynamic> json) =
      _$CompareSpecRowImpl.fromJson;

  @override
  String get attribute;
  @override
  Map<String, dynamic> get values;

  /// Create a copy of CompareSpecRow
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CompareSpecRowImplCopyWith<_$CompareSpecRowImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PartCompareResponse _$PartCompareResponseFromJson(Map<String, dynamic> json) {
  return _PartCompareResponse.fromJson(json);
}

/// @nodoc
mixin _$PartCompareResponse {
  List<PartModel> get parts => throw _privateConstructorUsedError;
  List<CompareSpecRow> get matrix => throw _privateConstructorUsedError;

  /// Serializes this PartCompareResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PartCompareResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PartCompareResponseCopyWith<PartCompareResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PartCompareResponseCopyWith<$Res> {
  factory $PartCompareResponseCopyWith(
          PartCompareResponse value, $Res Function(PartCompareResponse) then) =
      _$PartCompareResponseCopyWithImpl<$Res, PartCompareResponse>;
  @useResult
  $Res call({List<PartModel> parts, List<CompareSpecRow> matrix});
}

/// @nodoc
class _$PartCompareResponseCopyWithImpl<$Res, $Val extends PartCompareResponse>
    implements $PartCompareResponseCopyWith<$Res> {
  _$PartCompareResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PartCompareResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? parts = null,
    Object? matrix = null,
  }) {
    return _then(_value.copyWith(
      parts: null == parts
          ? _value.parts
          : parts // ignore: cast_nullable_to_non_nullable
              as List<PartModel>,
      matrix: null == matrix
          ? _value.matrix
          : matrix // ignore: cast_nullable_to_non_nullable
              as List<CompareSpecRow>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PartCompareResponseImplCopyWith<$Res>
    implements $PartCompareResponseCopyWith<$Res> {
  factory _$$PartCompareResponseImplCopyWith(_$PartCompareResponseImpl value,
          $Res Function(_$PartCompareResponseImpl) then) =
      __$$PartCompareResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<PartModel> parts, List<CompareSpecRow> matrix});
}

/// @nodoc
class __$$PartCompareResponseImplCopyWithImpl<$Res>
    extends _$PartCompareResponseCopyWithImpl<$Res, _$PartCompareResponseImpl>
    implements _$$PartCompareResponseImplCopyWith<$Res> {
  __$$PartCompareResponseImplCopyWithImpl(_$PartCompareResponseImpl _value,
      $Res Function(_$PartCompareResponseImpl) _then)
      : super(_value, _then);

  /// Create a copy of PartCompareResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? parts = null,
    Object? matrix = null,
  }) {
    return _then(_$PartCompareResponseImpl(
      parts: null == parts
          ? _value._parts
          : parts // ignore: cast_nullable_to_non_nullable
              as List<PartModel>,
      matrix: null == matrix
          ? _value._matrix
          : matrix // ignore: cast_nullable_to_non_nullable
              as List<CompareSpecRow>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PartCompareResponseImpl implements _PartCompareResponse {
  const _$PartCompareResponseImpl(
      {required final List<PartModel> parts,
      required final List<CompareSpecRow> matrix})
      : _parts = parts,
        _matrix = matrix;

  factory _$PartCompareResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$PartCompareResponseImplFromJson(json);

  final List<PartModel> _parts;
  @override
  List<PartModel> get parts {
    if (_parts is EqualUnmodifiableListView) return _parts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_parts);
  }

  final List<CompareSpecRow> _matrix;
  @override
  List<CompareSpecRow> get matrix {
    if (_matrix is EqualUnmodifiableListView) return _matrix;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_matrix);
  }

  @override
  String toString() {
    return 'PartCompareResponse(parts: $parts, matrix: $matrix)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PartCompareResponseImpl &&
            const DeepCollectionEquality().equals(other._parts, _parts) &&
            const DeepCollectionEquality().equals(other._matrix, _matrix));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_parts),
      const DeepCollectionEquality().hash(_matrix));

  /// Create a copy of PartCompareResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PartCompareResponseImplCopyWith<_$PartCompareResponseImpl> get copyWith =>
      __$$PartCompareResponseImplCopyWithImpl<_$PartCompareResponseImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PartCompareResponseImplToJson(
      this,
    );
  }
}

abstract class _PartCompareResponse implements PartCompareResponse {
  const factory _PartCompareResponse(
      {required final List<PartModel> parts,
      required final List<CompareSpecRow> matrix}) = _$PartCompareResponseImpl;

  factory _PartCompareResponse.fromJson(Map<String, dynamic> json) =
      _$PartCompareResponseImpl.fromJson;

  @override
  List<PartModel> get parts;
  @override
  List<CompareSpecRow> get matrix;

  /// Create a copy of PartCompareResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PartCompareResponseImplCopyWith<_$PartCompareResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
