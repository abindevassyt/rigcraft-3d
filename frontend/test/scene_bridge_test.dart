import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rigcraft_3d/features/viewer_3d/domain/mesh_builder.dart';
import 'package:rigcraft_3d/features/viewer_3d/domain/scene_bridge_commands.dart';
import 'package:rigcraft_3d/features/viewer_3d/presentation/scene_controller.dart';

void main() {
  test('SceneController handles Two-Tier load_part, snap_to_anchor, and collisions', () {
    final controller = SceneController();

    controller.loadAnchorsFromJsonString('''
    {
      "anchors": {
        "mobo_pcie_x16_primary": {
          "parent": "case_mobo_standoffs",
          "position": [0.0, -0.05, 0.04],
          "quaternion": [0.0, 0.0, 0.0, 1.0],
          "explode_offset": [0.2, 0.0, 0.0],
          "fallback_template": "triple_fan_gpu"
        }
      }
    }
    ''');

    // Tier-2 parametric fallback GPU (isHero3d: false)
    controller.loadPart(
      category: 'GPU',
      partId: 'gpu-1',
      dimensionsMm: {'length': 340.0, 'width': 150.0, 'height': 75.0},
      color: 'Black',
      isHero3d: false,
      label: 'RTX 4090',
    );

    final node = controller.state.nodes['gpu-1'];
    expect(node, isNotNull);
    expect(node!.anchorSlot, 'mobo_pcie_x16_primary');
    expect(node.parametricTemplate, 'triple_fan_gpu');
    expect(node.scaleMeters[0], closeTo(0.34, 0.001));

    controller.highlightCollisions(['gpu-1']);
    expect(controller.state.nodes['gpu-1']!.isColliding, isTrue);

    controller.setCameraMode(CameraMode.deskView);
    expect(controller.state.cameraMode, CameraMode.deskView);

    controller.setRgbSync('#FF2E63', 'RAINBOW');
    expect(controller.state.rgbHexColor, '#FF2E63');

    controller.setLighting(LightingPreset.daylight);
    expect(controller.state.lighting, LightingPreset.daylight);

    final actions = controller.state.commandLog.map((c) => c.action).toList();
    expect(actions, contains('load_part'));
    expect(actions, contains('snap_to_anchor'));
    expect(actions, contains('highlight_collisions'));
    expect(actions, contains('set_camera_mode'));
    expect(actions, contains('set_rgb_sync'));
    expect(actions, contains('set_lighting'));

    controller.selectPart('gpu-1');
    expect(controller.state.selectedPartId, 'gpu-1');
    controller.toggleAutoRotate();
    expect(controller.state.autoRotate, isFalse);

    final gpuFaces = MeshBuilder.buildPartMesh(
      partId: 'gpu-1',
      category: 'GPU',
      center: const Vec3(0, 0, 0),
      scaleMeters: const [0.34, 0.075, 0.15],
      dimensionsMm: const {'length': 340.0, 'width': 150.0, 'height': 75.0},
      baseColor: Colors.black,
      rgbAccent: Colors.cyanAccent,
      fanSpinAngle: 0.5,
      glassVisible: true,
      xrayMode: false,
    );
    expect(gpuFaces.length, greaterThan(12));
  });
}
