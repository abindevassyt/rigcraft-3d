import 'package:flutter/foundation.dart';

@immutable
class AIQuestionnaireAnswers {
  const AIQuestionnaireAnswers({
    this.totalBudget = 2000.0,
    this.strictBudget = true,
    this.currency = 'USD',
    this.region = 'US',
    this.budgetSplitPreference = 'balanced',
    this.primaryWorkload = 'gaming',
    this.targetResolution = '1440p',
    this.targetFps = 144,
    this.favoriteTitles = const <String>[],
    this.multitaskingHeavy = true,
    this.caseSize = 'Mid Tower',
    this.colorTheme = 'All-Black',
    this.rgbPreference = 'Subtle',
    this.glassPanel = true,
    this.acousticPriority = 'Balanced',
    this.storageTb = 2,
    this.wifiBluetoothRequired = true,
    this.overclockingInterest = false,
    this.upgradeHorizonYears = 4,
    this.brandPreferences = const <String, String>{},
    this.deskWidthCm = 140,
    this.deskDepthCm = 70,
    this.monitorCount = 1,
    this.monitorSizeInch = 27,
    this.monitorPanelType = 'IPS',
    this.keyboardLayout = 'TKL',
    this.keyboardSwitchFeel = 'Tactile',
    this.mouseGrip = 'Claw',
    this.audioPreference = 'Headset',
    this.webcamMicNeeded = false,
    this.upsNeeded = false,
    this.explanationTone = 'beginner',
  });

  final double totalBudget;
  final bool strictBudget;
  final String currency;
  final String region;
  final String budgetSplitPreference;
  final String primaryWorkload;
  final String targetResolution;
  final int targetFps;
  final List<String> favoriteTitles;
  final bool multitaskingHeavy;
  final String caseSize;
  final String colorTheme;
  final String rgbPreference;
  final bool glassPanel;
  final String acousticPriority;
  final int storageTb;
  final bool wifiBluetoothRequired;
  final bool overclockingInterest;
  final int upgradeHorizonYears;
  final Map<String, String> brandPreferences;
  final int deskWidthCm;
  final int deskDepthCm;
  final int monitorCount;
  final int monitorSizeInch;
  final String monitorPanelType;
  final String keyboardLayout;
  final String keyboardSwitchFeel;
  final String mouseGrip;
  final String audioPreference;
  final bool webcamMicNeeded;
  final bool upsNeeded;
  final String explanationTone;

  AIQuestionnaireAnswers copyWith({
    double? totalBudget,
    bool? strictBudget,
    String? currency,
    String? region,
    String? budgetSplitPreference,
    String? primaryWorkload,
    String? targetResolution,
    int? targetFps,
    List<String>? favoriteTitles,
    bool? multitaskingHeavy,
    String? caseSize,
    String? colorTheme,
    String? rgbPreference,
    bool? glassPanel,
    String? acousticPriority,
    int? storageTb,
    bool? wifiBluetoothRequired,
    bool? overclockingInterest,
    int? upgradeHorizonYears,
    Map<String, String>? brandPreferences,
    int? deskWidthCm,
    int? deskDepthCm,
    int? monitorCount,
    int? monitorSizeInch,
    String? monitorPanelType,
    String? keyboardLayout,
    String? keyboardSwitchFeel,
    String? mouseGrip,
    String? audioPreference,
    bool? webcamMicNeeded,
    bool? upsNeeded,
    String? explanationTone,
  }) {
    return AIQuestionnaireAnswers(
      totalBudget: totalBudget ?? this.totalBudget,
      strictBudget: strictBudget ?? this.strictBudget,
      currency: currency ?? this.currency,
      region: region ?? this.region,
      budgetSplitPreference:
          budgetSplitPreference ?? this.budgetSplitPreference,
      primaryWorkload: primaryWorkload ?? this.primaryWorkload,
      targetResolution: targetResolution ?? this.targetResolution,
      targetFps: targetFps ?? this.targetFps,
      favoriteTitles: favoriteTitles ?? this.favoriteTitles,
      multitaskingHeavy: multitaskingHeavy ?? this.multitaskingHeavy,
      caseSize: caseSize ?? this.caseSize,
      colorTheme: colorTheme ?? this.colorTheme,
      rgbPreference: rgbPreference ?? this.rgbPreference,
      glassPanel: glassPanel ?? this.glassPanel,
      acousticPriority: acousticPriority ?? this.acousticPriority,
      storageTb: storageTb ?? this.storageTb,
      wifiBluetoothRequired:
          wifiBluetoothRequired ?? this.wifiBluetoothRequired,
      overclockingInterest: overclockingInterest ?? this.overclockingInterest,
      upgradeHorizonYears: upgradeHorizonYears ?? this.upgradeHorizonYears,
      brandPreferences: brandPreferences ?? this.brandPreferences,
      deskWidthCm: deskWidthCm ?? this.deskWidthCm,
      deskDepthCm: deskDepthCm ?? this.deskDepthCm,
      monitorCount: monitorCount ?? this.monitorCount,
      monitorSizeInch: monitorSizeInch ?? this.monitorSizeInch,
      monitorPanelType: monitorPanelType ?? this.monitorPanelType,
      keyboardLayout: keyboardLayout ?? this.keyboardLayout,
      keyboardSwitchFeel: keyboardSwitchFeel ?? this.keyboardSwitchFeel,
      mouseGrip: mouseGrip ?? this.mouseGrip,
      audioPreference: audioPreference ?? this.audioPreference,
      webcamMicNeeded: webcamMicNeeded ?? this.webcamMicNeeded,
      upsNeeded: upsNeeded ?? this.upsNeeded,
      explanationTone: explanationTone ?? this.explanationTone,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'total_budget': totalBudget,
        'strict_budget': strictBudget,
        'currency': currency,
        'region': region,
        'budget_split_preference': budgetSplitPreference,
        'primary_workload': primaryWorkload,
        'target_resolution': targetResolution,
        'target_fps': targetFps,
        'favorite_titles': favoriteTitles,
        'multitasking_heavy': multitaskingHeavy,
        'case_size': caseSize,
        'color_theme': colorTheme,
        'rgb_preference': rgbPreference,
        'glass_panel': glassPanel,
        'acoustic_priority': acousticPriority,
        'storage_tb': storageTb,
        'wifi_bluetooth_required': wifiBluetoothRequired,
        'overclocking_interest': overclockingInterest,
        'upgrade_horizon_years': upgradeHorizonYears,
        'brand_preferences': brandPreferences,
        'desk_width_cm': deskWidthCm,
        'desk_depth_cm': deskDepthCm,
        'monitor_count': monitorCount,
        'monitor_size_inch': monitorSizeInch,
        'monitor_panel_type': monitorPanelType,
        'keyboard_layout': keyboardLayout,
        'keyboard_switch_feel': keyboardSwitchFeel,
        'mouse_grip': mouseGrip,
        'audio_preference': audioPreference,
        'webcam_mic_needed': webcamMicNeeded,
        'ups_needed': upsNeeded,
        'explanation_tone': explanationTone,
      };

  factory AIQuestionnaireAnswers.fromJson(Map<String, dynamic> json) {
    return AIQuestionnaireAnswers(
      totalBudget: (json['total_budget'] as num?)?.toDouble() ?? 2000.0,
      strictBudget: json['strict_budget'] as bool? ?? true,
      currency: json['currency'] as String? ?? 'USD',
      region: json['region'] as String? ?? 'US',
      budgetSplitPreference:
          json['budget_split_preference'] as String? ?? 'balanced',
      primaryWorkload: json['primary_workload'] as String? ?? 'gaming',
      targetResolution: json['target_resolution'] as String? ?? '1440p',
      targetFps: (json['target_fps'] as num?)?.toInt() ?? 144,
      favoriteTitles: (json['favorite_titles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      multitaskingHeavy: json['multitasking_heavy'] as bool? ?? true,
      caseSize: json['case_size'] as String? ?? 'Mid Tower',
      colorTheme: json['color_theme'] as String? ?? 'All-Black',
      rgbPreference: json['rgb_preference'] as String? ?? 'Subtle',
      glassPanel: json['glass_panel'] as bool? ?? true,
      acousticPriority: json['acoustic_priority'] as String? ?? 'Balanced',
      storageTb: (json['storage_tb'] as num?)?.toInt() ?? 2,
      wifiBluetoothRequired: json['wifi_bluetooth_required'] as bool? ?? true,
      overclockingInterest: json['overclocking_interest'] as bool? ?? false,
      upgradeHorizonYears:
          (json['upgrade_horizon_years'] as num?)?.toInt() ?? 4,
      brandPreferences:
          (json['brand_preferences'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, v.toString()),
              ) ??
              const <String, String>{},
      deskWidthCm: (json['desk_width_cm'] as num?)?.toInt() ?? 140,
      deskDepthCm: (json['desk_depth_cm'] as num?)?.toInt() ?? 70,
      monitorCount: (json['monitor_count'] as num?)?.toInt() ?? 1,
      monitorSizeInch: (json['monitor_size_inch'] as num?)?.toInt() ?? 27,
      monitorPanelType: json['monitor_panel_type'] as String? ?? 'IPS',
      keyboardLayout: json['keyboard_layout'] as String? ?? 'TKL',
      keyboardSwitchFeel: json['keyboard_switch_feel'] as String? ?? 'Tactile',
      mouseGrip: json['mouse_grip'] as String? ?? 'Claw',
      audioPreference: json['audio_preference'] as String? ?? 'Headset',
      webcamMicNeeded: json['webcam_mic_needed'] as bool? ?? false,
      upsNeeded: json['ups_needed'] as bool? ?? false,
      explanationTone: json['explanation_tone'] as String? ?? 'beginner',
    );
  }
}

@immutable
class AIReasoningPart {
  const AIReasoningPart({
    required this.partId,
    required this.category,
    required this.brand,
    required this.modelName,
    required this.price,
    required this.tdpWatts,
    required this.color,
    required this.dimensionsMm,
    this.model3dUrl,
    this.isHero3d = false,
    this.specs = const <String, dynamic>{},
    required this.reasoning,
    required this.anchorSlot,
  });

  final String partId;
  final String category;
  final String brand;
  final String modelName;
  final double price;
  final int tdpWatts;
  final String color;
  final Map<String, double> dimensionsMm;
  final String? model3dUrl;
  final bool isHero3d;
  final Map<String, dynamic> specs;
  final String reasoning;
  final String anchorSlot;

  factory AIReasoningPart.fromJson(Map<String, dynamic> json) {
    final dimsRaw = json['dimensions_mm'] as Map<String, dynamic>? ?? const {};
    return AIReasoningPart(
      partId: json['part_id'] as String,
      category: json['category'] as String,
      brand: json['brand'] as String,
      modelName: json['model_name'] as String,
      price: (json['price'] as num).toDouble(),
      tdpWatts: (json['tdp_watts'] as num?)?.toInt() ?? 0,
      color: json['color'] as String? ?? 'Black',
      dimensionsMm: dimsRaw.map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
      model3dUrl: json['model_3d_url'] as String?,
      isHero3d: json['is_hero_3d'] as bool? ?? false,
      specs: json['specs'] as Map<String, dynamic>? ?? const {},
      reasoning: json['reasoning'] as String? ?? '',
      anchorSlot: json['anchor_slot'] as String? ?? '',
    );
  }
}

@immutable
class TieredBuildOption {
  const TieredBuildOption({
    required this.tierName,
    required this.tagline,
    required this.workloadBadge,
    required this.totalPrice,
    required this.estimatedWattage,
    required this.recommendedPsuWattage,
    required this.parts,
    required this.compatibilityStatus,
    required this.anchorMap,
  });

  final String tierName;
  final String tagline;
  final String workloadBadge;
  final double totalPrice;
  final int estimatedWattage;
  final int recommendedPsuWattage;
  final List<AIReasoningPart> parts;
  final String compatibilityStatus;
  final Map<String, String> anchorMap;

  factory TieredBuildOption.fromJson(Map<String, dynamic> json) {
    final compat = json['compatibility'] as Map<String, dynamic>? ?? const {};
    return TieredBuildOption(
      tierName: json['tier_name'] as String,
      tagline: json['tagline'] as String? ?? '',
      workloadBadge: json['workload_badge'] as String? ?? '',
      totalPrice: (json['total_price'] as num).toDouble(),
      estimatedWattage: (json['estimated_wattage'] as num?)?.toInt() ?? 0,
      recommendedPsuWattage:
          (json['recommended_psu_wattage'] as num?)?.toInt() ?? 0,
      parts: (json['parts'] as List<dynamic>? ?? const [])
          .map((e) => AIReasoningPart.fromJson(e as Map<String, dynamic>))
          .toList(),
      compatibilityStatus: compat['status'] as String? ?? 'VALID',
      anchorMap: (json['anchor_map'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, v.toString())),
    );
  }
}

@immutable
class AIGenerateResponse {
  const AIGenerateResponse({
    required this.sessionId,
    required this.builds,
  });

  final String sessionId;
  final List<TieredBuildOption> builds;

  factory AIGenerateResponse.fromJson(Map<String, dynamic> json) {
    return AIGenerateResponse(
      sessionId: json['session_id'].toString(),
      builds: (json['builds'] as List<dynamic>? ?? const [])
          .map((e) => TieredBuildOption.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
