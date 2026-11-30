import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai_mode/domain/ai_models.dart';
import '../../manual_mode/presentation/manual_mode_providers.dart';
import '../domain/scene_bridge_commands.dart';

const Map<String, String> _categoryToAnchorSlot = <String, String>{
  'Case': 'scene_root_case',
  'Motherboard': 'case_mobo_standoffs',
  'CPU': 'mobo_cpu_socket',
  'Cooler': 'mobo_cooler_mount',
  'RAM': 'mobo_ram_slot_1_2',
  'GPU': 'mobo_pcie_x16_primary',
  'Storage': 'mobo_m2_slot_1',
  'PSU': 'case_psu_bay',
  'Fan': 'case_fan_front_1',
  'Monitor': 'desk_monitor_center',
  'Keyboard': 'desk_keyboard_center',
  'Mouse': 'desk_mouse_right',
  'Headphones': 'desk_headphone_stand',
  'Speakers': 'desk_speakers_lr',
  'Webcam': 'desk_monitor_top_webcam',
  'UPS': 'desk_floor_ups',
};

class SceneGraphState {
  const SceneGraphState({
    this.anchors = const <String, AnchorTransform>{},
    this.nodes = const <String, ScenePartNode>{},
    this.cameraMode = CameraMode.chassisView,
    this.lighting = LightingPreset.darkRoom,
    this.rgbHexColor = '#00E5FF',
    this.rgbEffect = 'BREATHING',
    this.glassPanelVisible = true,
    this.explodeProgress = 0.0,
    this.xrayMode = false,
    this.collisionPartIds = const <String>[],
    this.commandLog = const <SceneBridgeCommand>[],
    this.selectedPartId,
    this.autoRotate = true,
  });

  final Map<String, AnchorTransform> anchors;
  final Map<String, ScenePartNode> nodes;
  final CameraMode cameraMode;
  final LightingPreset lighting;
  final String rgbHexColor;
  final String rgbEffect;
  final bool glassPanelVisible;
  final double explodeProgress;
  final bool xrayMode;
  final List<String> collisionPartIds;
  final List<SceneBridgeCommand> commandLog;
  final String? selectedPartId;
  final bool autoRotate;

  SceneGraphState copyWith({
    Map<String, AnchorTransform>? anchors,
    Map<String, ScenePartNode>? nodes,
    CameraMode? cameraMode,
    LightingPreset? lighting,
    String? rgbHexColor,
    String? rgbEffect,
    bool? glassPanelVisible,
    double? explodeProgress,
    bool? xrayMode,
    List<String>? collisionPartIds,
    List<SceneBridgeCommand>? commandLog,
    String? selectedPartId,
    bool clearSelectedPart = false,
    bool? autoRotate,
  }) {
    return SceneGraphState(
      anchors: anchors ?? this.anchors,
      nodes: nodes ?? this.nodes,
      cameraMode: cameraMode ?? this.cameraMode,
      lighting: lighting ?? this.lighting,
      rgbHexColor: rgbHexColor ?? this.rgbHexColor,
      rgbEffect: rgbEffect ?? this.rgbEffect,
      glassPanelVisible: glassPanelVisible ?? this.glassPanelVisible,
      explodeProgress: explodeProgress ?? this.explodeProgress,
      xrayMode: xrayMode ?? this.xrayMode,
      collisionPartIds: collisionPartIds ?? this.collisionPartIds,
      commandLog: commandLog ?? this.commandLog,
      selectedPartId:
          clearSelectedPart ? null : (selectedPartId ?? this.selectedPartId),
      autoRotate: autoRotate ?? this.autoRotate,
    );
  }
}

class SceneController extends StateNotifier<SceneGraphState> {
  SceneController() : super(const SceneGraphState());

  Future<void> loadAnchorsManifest({AssetBundle? bundle}) async {
    try {
      final raw = await (bundle ?? rootBundle)
          .loadString('assets/3d/anchors.json');
      loadAnchorsFromJsonString(raw);
    } catch (_) {
      // Allow tests without bundled assets to inject JSON directly
    }
  }

  void loadAnchorsFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final rawAnchors =
        decoded['anchors'] as Map<String, dynamic>? ?? const {};
    final parsed = <String, AnchorTransform>{};
    for (final entry in rawAnchors.entries) {
      parsed[entry.key] = AnchorTransform.fromJson(
        entry.key,
        entry.value as Map<String, dynamic>,
      );
    }
    state = state.copyWith(anchors: parsed);
    snapToAnchor();
  }

  void syncFromActiveBuild(
    ActiveBuildState build,
    List<String> collisionPartIds,
  ) {
    final nextNodes = <String, ScenePartNode>{};
    for (final part in build.selectedByCategory.values) {
      final node = _createNodeFromPart(part);
      nextNodes[part.partId] = node.copyWith(
        isColliding: collisionPartIds.contains(part.partId),
      );
    }
    state = state.copyWith(
      nodes: nextNodes,
      collisionPartIds: collisionPartIds,
      rgbHexColor: build.rgbHexColor,
      rgbEffect: build.rgbEffect,
    );
    snapToAnchor();
    if (collisionPartIds.isNotEmpty) {
      highlightCollisions(collisionPartIds);
    }
  }

  ScenePartNode _createNodeFromPart(AIReasoningPart part) {
    final slot = part.anchorSlot.isNotEmpty
        ? part.anchorSlot
        : (_categoryToAnchorSlot[part.category] ?? 'desk_extra');
    final anchor = state.anchors[slot];

    // Tier-2 Parametric Fallback: scale from dimensions_mm (L/W/H) to meters
    final lenMm = part.dimensionsMm['length'] ?? 150.0;
    final widMm = part.dimensionsMm['width'] ?? 100.0;
    final hgtMm = part.dimensionsMm['height'] ?? 50.0;
    final scaleMeters = <double>[
      (lenMm / 1000.0).clamp(0.02, 1.5),
      (hgtMm / 1000.0).clamp(0.01, 1.5),
      (widMm / 1000.0).clamp(0.02, 1.5),
    ];

    final cmd = SceneBridgeCommand(
      action: 'load_part',
      payload: <String, dynamic>{
        'category': part.category,
        'part_id': part.partId,
        'model_3d_url': part.model3dUrl,
        'dimensions_mm': part.dimensionsMm,
        'color': part.color,
        'is_hero_3d': part.isHero3d,
        'tier': part.isHero3d ? 'TIER_1_HERO_GLB' : 'TIER_2_PARAMETRIC',
        'fallback_template': anchor?.fallbackTemplate ?? 'generic_box',
      },
    );
    _recordCommand(cmd);

    return ScenePartNode(
      partId: part.partId,
      category: part.category,
      label: '${part.brand} ${part.modelName}',
      anchorSlot: slot,
      dimensionsMm: part.dimensionsMm,
      color: part.color,
      isHero3d: part.isHero3d,
      model3dUrl: part.model3dUrl,
      parametricTemplate: anchor?.fallbackTemplate ?? 'generic_box',
      scaleMeters: scaleMeters,
    );
  }

  void loadPart({
    required String category,
    required String partId,
    String? model3dUrl,
    required Map<String, double> dimensionsMm,
    required String color,
    required bool isHero3d,
    String label = '',
  }) {
    final fakePart = AIReasoningPart(
      partId: partId,
      category: category,
      brand: '',
      modelName: label.isEmpty ? partId : label,
      price: 0,
      tdpWatts: 0,
      color: color,
      dimensionsMm: dimensionsMm,
      model3dUrl: model3dUrl,
      isHero3d: isHero3d,
      reasoning: '',
      anchorSlot: '',
    );
    final node = _createNodeFromPart(fakePart);
    final nextNodes = Map<String, ScenePartNode>.from(state.nodes)
      ..[partId] = node;
    state = state.copyWith(nodes: nextNodes);
    snapToAnchor();
  }

  void snapToAnchor() {
    final resolved = <String, ScenePartNode>{};
    for (final entry in state.nodes.entries) {
      final slot = _categoryToAnchorSlot[entry.value.category] ??
          entry.value.anchorSlot;
      final anchor = state.anchors[slot];
      resolved[entry.key] = entry.value.copyWith(
        anchorSlot: slot,
        parametricTemplate:
            anchor?.fallbackTemplate ?? entry.value.parametricTemplate,
      );
    }
    state = state.copyWith(nodes: resolved);
    _recordCommand(
      SceneBridgeCommand(
        action: 'snap_to_anchor',
        payload: <String, dynamic>{
          'anchored_nodes': resolved.values
              .map((n) => {'part_id': n.partId, 'slot': n.anchorSlot})
              .toList(),
        },
      ),
    );
  }

  void setCameraMode(CameraMode mode) {
    state = state.copyWith(cameraMode: mode);
    _recordCommand(
      SceneBridgeCommand(
        action: 'set_camera_mode',
        payload: <String, dynamic>{'mode': mode.wireName},
      ),
    );
  }

  void highlightCollisions(List<String> partIds) {
    final set = partIds.toSet();
    final updated = state.nodes.map(
      (id, node) => MapEntry(id, node.copyWith(isColliding: set.contains(id))),
    );
    state = state.copyWith(nodes: updated, collisionPartIds: partIds);
    _recordCommand(
      SceneBridgeCommand(
        action: 'highlight_collisions',
        payload: <String, dynamic>{'part_ids': partIds},
      ),
    );
  }

  void setRgbSync(String hexColor, String effect) {
    state = state.copyWith(rgbHexColor: hexColor, rgbEffect: effect);
    _recordCommand(
      SceneBridgeCommand(
        action: 'set_rgb_sync',
        payload: <String, dynamic>{'hex_color': hexColor, 'effect': effect},
      ),
    );
  }

  void setLighting(LightingPreset preset) {
    state = state.copyWith(lighting: preset);
    _recordCommand(
      SceneBridgeCommand(
        action: 'set_lighting',
        payload: <String, dynamic>{'preset': preset.wireName},
      ),
    );
  }

  void toggleGlassPanel() {
    state = state.copyWith(glassPanelVisible: !state.glassPanelVisible);
  }

  void setExplodeProgress(double value) {
    state = state.copyWith(explodeProgress: value.clamp(0.0, 1.0));
  }

  void toggleXrayMode() {
    state = state.copyWith(xrayMode: !state.xrayMode);
  }

  void selectPart(String? partId) {
    if (partId == null || partId == state.selectedPartId) {
      state = state.copyWith(clearSelectedPart: true);
    } else {
      state = state.copyWith(selectedPartId: partId);
    }
  }

  void toggleAutoRotate() {
    state = state.copyWith(autoRotate: !state.autoRotate);
  }

  void _recordCommand(SceneBridgeCommand command) {
    final nextLog = List<SceneBridgeCommand>.from(state.commandLog)
      ..add(command);
    if (nextLog.length > 40) {
      nextLog.removeAt(0);
    }
    state = state.copyWith(commandLog: nextLog);
  }
}

final sceneControllerProvider =
    StateNotifierProvider<SceneController, SceneGraphState>((ref) {
  final controller = SceneController();
  controller.loadAnchorsManifest();

  // Keep 3D scene synced whenever activeBuildProvider or validation changes
  ref.listen<ActiveBuildState>(activeBuildProvider, (_, nextBuild) {
    final collisions =
        ref.read(buildValidationProvider).valueOrNull?.collisionPartIds ??
            const <String>[];
    controller.syncFromActiveBuild(nextBuild, collisions);
  }, fireImmediately: true);

  ref.listen<AsyncValue<dynamic>>(buildValidationProvider, (_, nextVal) {
    final collisions = nextVal.valueOrNull?.collisionPartIds ?? const <String>[];
    controller.highlightCollisions(List<String>.from(collisions));
  });

  return controller;
});
