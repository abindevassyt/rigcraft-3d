import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../manual_mode/presentation/manual_mode_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/mesh_builder.dart';
import '../domain/scene_bridge_commands.dart';
import 'scene_controller.dart';

const Map<String, Color> categoryPalette = <String, Color>{
  'Case': Color(0xFF455A64),
  'Motherboard': Color(0xFF1E88E5),
  'CPU': Color(0xFFFFB300),
  'Cooler': Color(0xFF90A4AE),
  'RAM': Color(0xFFAB47BC),
  'GPU': Color(0xFF00BFA5),
  'Storage': Color(0xFFFF7043),
  'PSU': Color(0xFF5C6BC0),
  'Fan': Color(0xFF26C6DA),
  'Monitor': Color(0xFF29B6F6),
  'Keyboard': Color(0xFFFF8A65),
  'Mouse': Color(0xFF9CCC65),
  'Headphones': Color(0xFFEC407A),
  'Speakers': Color(0xFF8D6E63),
  'Webcam': Color(0xFF42A5F5),
  'UPS': Color(0xFFFFCA28),
};

class _HitPolygon {
  const _HitPolygon({required this.partId, required this.points});
  final String partId;
  final List<Offset> points;

  bool contains(Offset p) {
    var inside = false;
    for (var i = 0, j = points.length - 1; i < points.length; j = i++) {
      final xi = points[i].dx;
      final yi = points[i].dy;
      final xj = points[j].dx;
      final yj = points[j].dy;
      final intersect = ((yi > p.dy) != (yj > p.dy)) &&
          (p.dx <
              (xj - xi) *
                      (p.dy - yi) /
                      ((yj - yi) == 0 ? 1e-6 : (yj - yi)) +
                  xi);
      if (intersect) inside = !inside;
    }
    return inside;
  }
}

class SceneViewport extends ConsumerStatefulWidget {
  const SceneViewport({super.key});

  @override
  ConsumerState<SceneViewport> createState() => _SceneViewportState();
}

class _SceneViewportState extends ConsumerState<SceneViewport>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  double _elapsedSec = 0.0;
  double _fanAngleRad = 0.0;
  double _turntableRad = 0.0;
  double _rgbPhase = 0.0;

  double _yaw = 0.58;
  double _pitch = 0.28;
  double _zoom = 1.0;
  Offset _panOffset = Offset.zero;
  double _startZoom = 1.0;
  final List<_HitPolygon> _hitPolygons = <_HitPolygon>[];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (_lastElapsed == Duration.zero)
        ? 0.016
        : ((elapsed - _lastElapsed).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _lastElapsed = elapsed;

    final settings = ref.read(appSettingsProvider);
    final reducedMotion = settings.reducedMotion;
    final lowQuality = settings.renderQuality == 'Low';

    setState(() {
      _elapsedSec += dt;
      _rgbPhase = (_rgbPhase + dt * 0.12) % 1.0;

      if (!reducedMotion) {
        // 0.6s smooth ease-in ramp-up for realistic fan spin-up
        final ramp = (_elapsedSec / 0.6).clamp(0.0, 1.0);
        final easeRamp = ramp * ramp * (3 - 2 * ramp);
        // Visually smooth ~2.4 rev/s (avoids wagon-wheel aliasing) or slower on Low
        final targetRadPerSec = lowQuality ? 4.5 : 15.0;
        _fanAngleRad =
            (_fanAngleRad + dt * targetRadPerSec * easeRamp) % (200 * math.pi);

        if (ref.read(sceneControllerProvider).autoRotate) {
          _turntableRad = (_turntableRad + dt * 0.35) % (2 * math.pi);
        }
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _resetCamera() {
    setState(() {
      _yaw = 0.58;
      _pitch = 0.28;
      _zoom = 1.0;
      _panOffset = Offset.zero;
    });
  }

  void _handleTap(TapUpDetails details) {
    final pos = details.localPosition;
    for (var i = _hitPolygons.length - 1; i >= 0; i--) {
      if (_hitPolygons[i].contains(pos)) {
        ref
            .read(sceneControllerProvider.notifier)
            .selectPart(_hitPolygons[i].partId);
        return;
      }
    }
    ref.read(sceneControllerProvider.notifier).selectPart(null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final scene = ref.watch(sceneControllerProvider);
    final controller = ref.read(sceneControllerProvider.notifier);
    final isDarkRoom = scene.lighting == LightingPreset.darkRoom;
    final baseZoom = scene.cameraMode == CameraMode.deskView ? 0.64 : 1.25;
    final selectedNode =
        scene.selectedPartId != null ? scene.nodes[scene.selectedPartId] : null;

    return Stack(
      children: [
        Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              setState(() {
                _zoom = (_zoom - event.scrollDelta.dy * 0.0012).clamp(0.4, 3.0);
              });
            }
          },
          child: GestureDetector(
            onTapUp: _handleTap,
            onScaleStart: (_) {
              _startZoom = _zoom;
              if (scene.autoRotate) {
                controller.toggleAutoRotate();
              }
            },
            onScaleUpdate: (details) {
              setState(() {
                if (details.pointerCount >= 2) {
                  _zoom = (_startZoom * details.scale).clamp(0.4, 3.0);
                  _panOffset += details.focalPointDelta;
                } else {
                  _yaw += details.focalPointDelta.dx * 0.011;
                  _pitch = (_pitch + details.focalPointDelta.dy * 0.011)
                      .clamp(-1.25, 1.25);
                }
              });
            },
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 360),
              tween: Tween<double>(end: baseZoom * _zoom),
              builder: (context, animatedZoom, _) {
                final effectiveYaw =
                    scene.autoRotate ? _yaw + _turntableRad : _yaw;
                return Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.15,
                      colors: isDarkRoom
                          ? [
                              colors.backdropGradientStart,
                              colors.backdropGradientEnd,
                            ]
                          : [
                              AppColors.light.backdropGradientStart,
                              AppColors.light.backdropGradientEnd,
                            ],
                    ),
                  ),
                  child: CustomPaint(
                    painter: _Scene3DPainter(
                      scene: scene,
                      yaw: effectiveYaw,
                      pitch: _pitch,
                      zoom: animatedZoom,
                      panOffset: _panOffset,
                      fanAngleRad: _fanAngleRad,
                      rgbPhase: _rgbPhase,
                      hitOutput: _hitPolygons,
                    ),
                    child: const SizedBox.expand(),
                  ),
                );
              },
            ),
          ),
        ),

        // Floating Glass Color Legend (Top-Left)
        if (scene.nodes.isNotEmpty)
          Positioned(
            top: 10,
            left: 10,
            right: 70,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: scene.nodes.values.map((n) {
                  final col = categoryPalette[n.category] ?? colors.accentCyan;
                  final isSel = scene.selectedPartId == n.partId;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: () => controller.selectPart(n.partId),
                      child: GlassSurface(
                        tier: GlassTier.floating,
                        borderRadius: 999,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        borderColor: isSel
                            ? colors.accentCyan
                            : col.withValues(alpha: 0.75),
                        glowColor: isSel ? colors.accentCyan : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: col,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              n.category,
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

        // Interactive Camera Overlay Controls (Bottom-Right)
        Positioned(
          bottom: 12,
          right: 12,
          child: GlassSurface(
            tier: GlassTier.floating,
            borderRadius: 999,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: scene.autoRotate ? 'Pause Turntable' : 'Auto-Rotate',
                  icon: Icon(
                    scene.autoRotate ? Icons.pause : Icons.threesixty,
                  ),
                  onPressed: controller.toggleAutoRotate,
                ),
                IconButton(
                  tooltip: 'Reset Camera',
                  icon: const Icon(Icons.center_focus_strong),
                  onPressed: _resetCamera,
                ),
              ],
            ),
          ),
        ),

        // Interactive Part Inspector HUD (Bottom-Left)
        if (selectedNode != null)
          Positioned(
            bottom: 12,
            left: 12,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 290),
              child: GlassSurface(
                tier: GlassTier.floating,
                padding: const EdgeInsets.all(12),
                borderColor: colors.accentCyan.withValues(alpha: 0.6),
                glowColor: colors.accentCyan,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: categoryPalette[selectedNode.category] ??
                                colors.accentCyan,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          selectedNode.category,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => controller.selectPart(null),
                        ),
                      ],
                    ),
                    Text(
                      selectedNode.label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Slot: ${selectedNode.anchorSlot}\n'
                      'Dims: ${selectedNode.dimensionsMm['length'] ?? 0} × '
                      '${selectedNode.dimensionsMm['width'] ?? 0} × '
                      '${selectedNode.dimensionsMm['height'] ?? 0} mm',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        ref
                            .read(activeBuildProvider.notifier)
                            .removeCategory(selectedNode.category);
                        controller.selectPart(null);
                      },
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Remove'),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProjectedFace {
  const _ProjectedFace({
    required this.points,
    required this.depth,
    required this.fillColor,
    required this.strokeColor,
    required this.strokeWidth,
    required this.partId,
  });

  final List<Offset> points;
  final double depth;
  final Color fillColor;
  final Color strokeColor;
  final double strokeWidth;
  final String partId;
}

class _Scene3DPainter extends CustomPainter {
  _Scene3DPainter({
    required this.scene,
    required this.yaw,
    required this.pitch,
    required this.zoom,
    required this.panOffset,
    required this.fanAngleRad,
    required this.rgbPhase,
    required this.hitOutput,
  });

  final SceneGraphState scene;
  final double yaw;
  final double pitch;
  final double zoom;
  final Offset panOffset;
  final double fanAngleRad;
  final double rgbPhase;
  final List<_HitPolygon> hitOutput;

  Color _parseHexColor(String hex, Color fallback) {
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    }
    return fallback;
  }

  Color _computeRgbAccent() {
    final base = _parseHexColor(scene.rgbHexColor, Colors.cyanAccent);
    if (scene.rgbEffect == 'RAINBOW') {
      return HSVColor.fromAHSV(1.0, (rgbPhase * 360.0) % 360.0, 0.9, 1.0)
          .toColor();
    }
    if (scene.rgbEffect == 'BREATHING') {
      final pulse =
          0.45 + 0.55 * (0.5 + 0.5 * math.sin(rgbPhase * 4 * math.pi));
      return base.withValues(alpha: pulse);
    }
    return base;
  }

  Vec3 _rotate(Vec3 p) {
    final cosY = math.cos(yaw);
    final sinY = math.sin(yaw);
    final cosP = math.cos(pitch);
    final sinP = math.sin(pitch);

    final x1 = p.x * cosY - p.z * sinY;
    final z1 = p.x * sinY + p.z * cosY;
    final y2 = p.y * cosP - z1 * sinP;
    final z2 = p.y * sinP + z1 * cosP;
    return Vec3(x1, y2, z2);
  }

  Offset _projectVec(Vec3 rotated, Size size) {
    final perspective = 2.6 / (2.6 - rotated.z.clamp(-1.6, 2.0));
    final scale = math.min(size.width, size.height) * 0.52 * zoom * perspective;
    return Offset(
      size.width * 0.5 + panOffset.dx + rotated.x * scale,
      size.height * 0.54 + panOffset.dy - rotated.y * scale,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final isDarkRoom = scene.lighting == LightingPreset.darkRoom;
    final rgbAccent = _computeRgbAccent();
    final lightDir = const Vec3(0.45, 0.80, 0.65).normalized();

    final allFaces = <Face3D>[];

    final towerAnchor = scene.anchors['desk_pc_tower'];
    final towerOffset = (scene.cameraMode == CameraMode.deskView && towerAnchor != null)
        ? Vec3(
            towerAnchor.position[0],
            towerAnchor.position[1],
            towerAnchor.position[2],
          )
        : const Vec3(0, 0, 0);

    if (scene.cameraMode == CameraMode.deskView) {
      allFaces.addAll(
        MeshBuilder.box(
          center: const Vec3(0.0, -0.04, -0.04),
          size: const Vec3(1.65, 0.03, 0.80),
          color: isDarkRoom ? const Color(0xFF262E3F) : const Color(0xFF9AA9BE),
          partId: '__desk__',
        ),
      );
      allFaces.addAll(
        MeshBuilder.box(
          center: const Vec3(0.0, -0.04, 0.365),
          size: const Vec3(1.65, 0.008, 0.008),
          color: rgbAccent,
          partId: '__desk__',
          isEmissive: true,
        ),
      );
    }

    const accessoryCategories = {
      'Monitor',
      'Keyboard',
      'Mouse',
      'Headphones',
      'Speakers',
      'Webcam',
      'UPS',
    };

    for (final node in scene.nodes.values) {
      final isAccessory = accessoryCategories.contains(node.category);

      if (scene.cameraMode == CameraMode.chassisView && isAccessory) {
        continue;
      }

      final anchor = scene.anchors[node.anchorSlot];
      final basePos = anchor?.position ?? const [0.0, 0.0, 0.0];
      final exp = anchor?.explodeOffset ?? const [0.0, 0.0, 0.0];
      var center = Vec3(
        basePos[0] + exp[0] * scene.explodeProgress,
        basePos[1] + exp[1] * scene.explodeProgress,
        basePos[2] + exp[2] * scene.explodeProgress,
      );

      // Flush mount inward offset for Case Fans (thickness/2 + 0.5mm tolerance)
      if (node.category == 'Fan') {
        final thickM =
            ((node.dimensionsMm['height'] ?? 25.0) / 1000.0).clamp(0.015, 0.038);
        center = center + Vec3(-(thickM * 0.5 + 0.0005), 0, 0);
      }

      if (!isAccessory && scene.cameraMode == CameraMode.deskView) {
        center = center + towerOffset;
      }

      final baseColor = node.isColliding
          ? Colors.redAccent
          : (categoryPalette[node.category] ?? const Color(0xFF465369));

      // Deterministic randomized initial angle per fan so multiple fans don't lockstep
      final phaseOffset = (node.partId.hashCode % 360) * math.pi / 180.0;

      allFaces.addAll(
        MeshBuilder.buildPartMesh(
          partId: node.partId,
          category: node.category,
          center: center,
          scaleMeters: node.scaleMeters,
          dimensionsMm: node.dimensionsMm,
          baseColor: baseColor,
          rgbAccent: node.isColliding ? Colors.redAccent : rgbAccent,
          fanSpinAngle: fanAngleRad + phaseOffset,
          glassVisible: scene.glassPanelVisible,
          xrayMode: scene.xrayMode,
        ),
      );
    }

    final projected = <_ProjectedFace>[];
    for (final face in allFaces) {
      final rotVerts = face.vertices.map(_rotate).toList();
      final e1 = rotVerts[1] - rotVerts[0];
      final e2 = rotVerts[2] - rotVerts[0];
      final normal = e1.cross(e2).normalized();

      if (!face.isGlass &&
          !face.wireframeOnly &&
          !face.isDoubleSided &&
          normal.z < -0.05) {
        continue;
      }

      final avgDepth =
          (rotVerts.fold(0.0, (s, v) => s + v.z) / rotVerts.length) +
              face.depthBias;
      final points = rotVerts.map((v) => _projectVec(v, size)).toList();

      final isSelected = scene.selectedPartId == face.partId;
      final isColliding = scene.collisionPartIds.contains(face.partId);

      Color fill;
      if (face.wireframeOnly) {
        fill = face.color.withValues(alpha: 0.14);
      } else if (face.isEmissive || face.isGlass) {
        fill = face.color;
      } else {
        final ndotl = math.max(0.32, normal.dot(lightDir).abs());
        fill = Color.lerp(Colors.black, face.color, ndotl) ?? face.color;
      }

      final strokeColor = isColliding
          ? Colors.redAccent
          : isSelected
              ? Colors.cyanAccent
              : face.isGlass
                  ? Colors.lightBlueAccent.withValues(alpha: 0.6)
                  : fill.withValues(alpha: 0.92);

      projected.add(
        _ProjectedFace(
          points: points,
          depth: avgDepth,
          fillColor: fill,
          strokeColor: strokeColor,
          strokeWidth: (isColliding || isSelected) ? 2.2 : 0.9,
          partId: face.partId,
        ),
      );
    }

    projected.sort((a, b) => a.depth.compareTo(b.depth));

    hitOutput.clear();
    for (final pf in projected) {
      final path = Path()..addPolygon(pf.points, true);
      canvas.drawPath(path, Paint()..color = pf.fillColor);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = pf.strokeWidth
          ..color = pf.strokeColor,
      );
      if (pf.partId != '__desk__') {
        hitOutput.add(_HitPolygon(partId: pf.partId, points: pf.points));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Scene3DPainter oldDelegate) => true;
}
