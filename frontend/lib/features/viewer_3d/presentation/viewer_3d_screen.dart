import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/scene_bridge_commands.dart';
import 'scene_controller.dart';
import 'scene_viewport.dart';

class Viewer3DScreen extends ConsumerWidget {
  const Viewer3DScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = ref.watch(sceneControllerProvider);
    final controller = ref.read(sceneControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('3D Assembly Viewport'),
        actions: [
          SegmentedButton<CameraMode>(
            segments: const [
              ButtonSegment(
                value: CameraMode.chassisView,
                icon: Icon(Icons.memory),
                label: Text('Chassis'),
              ),
              ButtonSegment(
                value: CameraMode.deskView,
                icon: Icon(Icons.desk),
                label: Text('Desk'),
              ),
            ],
            selected: {scene.cameraMode},
            onSelectionChanged: (sel) => controller.setCameraMode(sel.first),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (scene.collisionPartIds.isNotEmpty)
            MaterialBanner(
              backgroundColor: Colors.red.withValues(alpha: 0.15),
              content: Text(
                'Physical clearance collision detected on ${scene.collisionPartIds.length} part(s) — highlighted in glowing red.',
              ),
              actions: [
                TextButton(
                  onPressed: () => controller.highlightCollisions(const []),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          const Expanded(
            child: SceneViewport(),
          ),
          _SceneControlsBar(scene: scene, controller: controller),
        ],
      ),
    );
  }
}

class _SceneControlsBar extends StatelessWidget {
  const _SceneControlsBar({
    required this.scene,
    required this.controller,
  });

  final SceneGraphState scene;
  final SceneController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text('Explode'),
                  Expanded(
                    child: Slider(
                      value: scene.explodeProgress,
                      onChanged: controller.setExplodeProgress,
                    ),
                  ),
                  FilterChip(
                    label: const Text('Glass'),
                    selected: scene.glassPanelVisible,
                    onSelected: (_) => controller.toggleGlassPanel(),
                  ),
                  const SizedBox(width: 6),
                  FilterChip(
                    label: const Text('X-Ray'),
                    selected: scene.xrayMode,
                    onSelected: (_) => controller.toggleXrayMode(),
                  ),
                ],
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Daylight'),
                      selected: scene.lighting == LightingPreset.daylight,
                      onSelected: (_) =>
                          controller.setLighting(LightingPreset.daylight),
                    ),
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: const Text('Dark Room'),
                      selected: scene.lighting == LightingPreset.darkRoom,
                      onSelected: (_) =>
                          controller.setLighting(LightingPreset.darkRoom),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: scene.rgbEffect,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'STATIC', child: Text('Static RGB')),
                        DropdownMenuItem(value: 'BREATHING', child: Text('Breathing')),
                        DropdownMenuItem(value: 'RAINBOW', child: Text('Rainbow')),
                      ],
                      onChanged: (eff) {
                        if (eff != null) {
                          controller.setRgbSync(scene.rgbHexColor, eff);
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    ...[
                      '#00E5FF',
                      '#FF2E63',
                      '#7C4DFF',
                      '#00E676',
                    ].map(
                      (hex) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(hex),
                          onPressed: () =>
                              controller.setRgbSync(hex, scene.rgbEffect),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
