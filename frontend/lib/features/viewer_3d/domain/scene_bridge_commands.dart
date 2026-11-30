import 'package:flutter/foundation.dart';

enum CameraMode {
  chassisView('CHASSIS_VIEW'),
  deskView('DESK_VIEW');

  const CameraMode(this.wireName);
  final String wireName;
}

enum LightingPreset {
  daylight('DAYLIGHT'),
  darkRoom('DARK_ROOM');

  const LightingPreset(this.wireName);
  final String wireName;
}

@immutable
class AnchorTransform {
  const AnchorTransform({
    required this.slotId,
    required this.parent,
    required this.position,
    required this.quaternion,
    required this.explodeOffset,
    required this.fallbackTemplate,
  });

  final String slotId;
  final String parent;
  final List<double> position;
  final List<double> quaternion;
  final List<double> explodeOffset;
  final String fallbackTemplate;

  factory AnchorTransform.fromJson(String slotId, Map<String, dynamic> json) {
    List<double> toVec(String key, List<double> fallback) {
      final raw = json[key] as List<dynamic>?;
      if (raw == null) return fallback;
      return raw.map((e) => (e as num).toDouble()).toList();
    }

    return AnchorTransform(
      slotId: slotId,
      parent: json['parent'] as String? ?? 'scene_root_case',
      position: toVec('position', const [0, 0, 0]),
      quaternion: toVec('quaternion', const [0, 0, 0, 1]),
      explodeOffset: toVec('explode_offset', const [0, 0, 0]),
      fallbackTemplate: json['fallback_template'] as String? ?? 'generic_box',
    );
  }
}

@immutable
class ScenePartNode {
  const ScenePartNode({
    required this.partId,
    required this.category,
    required this.label,
    required this.anchorSlot,
    required this.dimensionsMm,
    required this.color,
    required this.isHero3d,
    this.model3dUrl,
    this.parametricTemplate = 'generic_box',
    this.scaleMeters = const [0.1, 0.1, 0.1],
    this.isColliding = false,
  });

  final String partId;
  final String category;
  final String label;
  final String anchorSlot;
  final Map<String, double> dimensionsMm;
  final String color;
  final bool isHero3d;
  final String? model3dUrl;
  final String parametricTemplate;
  final List<double> scaleMeters;
  final bool isColliding;

  ScenePartNode copyWith({
    String? anchorSlot,
    String? parametricTemplate,
    List<double>? scaleMeters,
    bool? isColliding,
  }) {
    return ScenePartNode(
      partId: partId,
      category: category,
      label: label,
      anchorSlot: anchorSlot ?? this.anchorSlot,
      dimensionsMm: dimensionsMm,
      color: color,
      isHero3d: isHero3d,
      model3dUrl: model3dUrl,
      parametricTemplate: parametricTemplate ?? this.parametricTemplate,
      scaleMeters: scaleMeters ?? this.scaleMeters,
      isColliding: isColliding ?? this.isColliding,
    );
  }
}

@immutable
class SceneBridgeCommand {
  const SceneBridgeCommand({
    required this.action,
    required this.payload,
  });

  final String action;
  final Map<String, dynamic> payload;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'action': action,
        'payload': payload,
      };
}
