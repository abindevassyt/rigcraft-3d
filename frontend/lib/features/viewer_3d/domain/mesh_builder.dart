import 'dart:math' as math;
import 'package:flutter/material.dart';

@immutable
class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);

  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;

  Vec3 cross(Vec3 o) => Vec3(
        y * o.z - z * o.y,
        z * o.x - x * o.z,
        x * o.y - y * o.x,
      );

  Vec3 normalized() {
    final len = math.sqrt(x * x + y * y + z * z);
    if (len < 1e-8) return const Vec3(0, 0, 1);
    return Vec3(x / len, y / len, z / len);
  }
}

class Face3D {
  const Face3D({
    required this.vertices,
    required this.color,
    required this.partId,
    this.isEmissive = false,
    this.isGlass = false,
    this.wireframeOnly = false,
    this.isDoubleSided = false,
    this.depthBias = 0.0,
  });

  final List<Vec3> vertices;
  final Color color;
  final String partId;
  final bool isEmissive;
  final bool isGlass;
  final bool wireframeOnly;
  final bool isDoubleSided;
  final double depthBias;
}

class MeshBuilder {
  const MeshBuilder._();

  static List<Face3D> box({
    required Vec3 center,
    required Vec3 size,
    required Color color,
    required String partId,
    bool isEmissive = false,
    bool isGlass = false,
    bool wireframeOnly = false,
    double depthBias = 0.0,
  }) {
    final hx = size.x * 0.5;
    final hy = size.y * 0.5;
    final hz = size.z * 0.5;

    final p000 = Vec3(center.x - hx, center.y - hy, center.z - hz);
    final p100 = Vec3(center.x + hx, center.y - hy, center.z - hz);
    final p110 = Vec3(center.x + hx, center.y + hy, center.z - hz);
    final p010 = Vec3(center.x - hx, center.y + hy, center.z - hz);
    final p001 = Vec3(center.x - hx, center.y - hy, center.z + hz);
    final p101 = Vec3(center.x + hx, center.y - hy, center.z + hz);
    final p111 = Vec3(center.x + hx, center.y + hy, center.z + hz);
    final p011 = Vec3(center.x - hx, center.y + hy, center.z + hz);

    return [
      Face3D(vertices: [p001, p101, p111, p011], color: color, partId: partId, isEmissive: isEmissive, isGlass: isGlass, wireframeOnly: wireframeOnly, depthBias: depthBias),
      Face3D(vertices: [p100, p000, p010, p110], color: color, partId: partId, isEmissive: isEmissive, isGlass: isGlass, wireframeOnly: wireframeOnly, depthBias: depthBias),
      Face3D(vertices: [p101, p100, p110, p111], color: color, partId: partId, isEmissive: isEmissive, isGlass: isGlass, wireframeOnly: wireframeOnly, depthBias: depthBias),
      Face3D(vertices: [p000, p001, p011, p010], color: color, partId: partId, isEmissive: isEmissive, isGlass: isGlass, wireframeOnly: wireframeOnly, depthBias: depthBias),
      Face3D(vertices: [p011, p111, p110, p010], color: color, partId: partId, isEmissive: isEmissive, isGlass: isGlass, wireframeOnly: wireframeOnly, depthBias: depthBias),
      Face3D(vertices: [p000, p100, p101, p001], color: color, partId: partId, isEmissive: isEmissive, isGlass: isGlass, wireframeOnly: wireframeOnly, depthBias: depthBias),
    ];
  }

  /// Strict FanRoot -> FanFrame (static, full metric depth) + FanRotor (animated).
  /// Scales X/Y to [diameterMeters] (0.120m or 0.140m) and Z strictly to
  /// [thicknessMeters] (0.025m standard, 0.015m slim, 0.030m thick).
  static List<Face3D> buildFanAssembly({
    required Vec3 center,
    required double diameterMeters,
    required double thicknessMeters,
    required double spinAngle,
    required Color frameColor,
    required Color bladeColor,
    required Color ringColor,
    required String partId,
    String axis = 'z', // 'x' | 'y' | 'z'
    bool includeHousingFrame = true,
  }) {
    final faces = <Face3D>[];
    final radius = diameterMeters * 0.5;
    final halfD = thicknessMeters * 0.5;
    // Recessed 2.5mm inside the frame depth so blades never clip outside housing
    final rotorOffset = (halfD - 0.0025).clamp(0.002, halfD);

    Vec3 onPlane(double u, double v, double normalOffset) {
      switch (axis) {
        case 'x':
          return Vec3(center.x + normalOffset, center.y + v, center.z + u);
        case 'y':
          return Vec3(center.x + u, center.y + normalOffset, center.z + v);
        default:
          return Vec3(center.x + u, center.y + v, center.z + normalOffset);
      }
    }

    Vec3 orientedSize(double uSize, double vSize, double dSize) {
      switch (axis) {
        case 'x':
          return Vec3(dSize, vSize, uSize);
        case 'y':
          return Vec3(uSize, dSize, vSize);
        default:
          return Vec3(uSize, vSize, dSize);
      }
    }

    // --- 1. STATIC FanFrame (4 outer rails + corner screw pads + 4 rear struts) ---
    if (includeHousingFrame) {
      final railThick = diameterMeters * 0.10;
      final railSpan = diameterMeters;
      final railOffset = radius - railThick * 0.5;

      // Top & Bottom frame rails (full thicknessMeters depth!)
      faces.addAll(box(
        center: onPlane(0, railOffset, 0),
        size: orientedSize(railSpan, railThick, thicknessMeters),
        color: frameColor,
        partId: partId,
      ));
      faces.addAll(box(
        center: onPlane(0, -railOffset, 0),
        size: orientedSize(railSpan, railThick, thicknessMeters),
        color: frameColor,
        partId: partId,
      ));
      // Left & Right frame rails
      faces.addAll(box(
        center: onPlane(-railOffset, 0, 0),
        size: orientedSize(railThick, railSpan - railThick * 2, thicknessMeters),
        color: frameColor,
        partId: partId,
      ));
      faces.addAll(box(
        center: onPlane(railOffset, 0, 0),
        size: orientedSize(railThick, railSpan - railThick * 2, thicknessMeters),
        color: frameColor,
        partId: partId,
      ));

      // 4 Rear stator support struts at -halfD + 2mm
      for (var s = 0; s < 4; s++) {
        final sa = s * math.pi / 2 + math.pi / 4;
        faces.addAll(box(
          center: onPlane(
            math.cos(sa) * radius * 0.48,
            math.sin(sa) * radius * 0.48,
            -halfD + 0.002,
          ),
          size: orientedSize(0.006, 0.006, 0.004),
          color: frameColor.withValues(alpha: 0.9),
          partId: partId,
        ));
      }
    }

    // Static outer 12-segment ARGB diffuser ring
    const segs = 12;
    final rInner = radius * 0.80;
    final rOuter = radius * 0.90;
    for (var i = 0; i < segs; i++) {
      final a0 = i * 2 * math.pi / segs;
      final a1 = (i + 1) * 2 * math.pi / segs;
      faces.add(
        Face3D(
          vertices: [
            onPlane(math.cos(a0) * rInner, math.sin(a0) * rInner, rotorOffset),
            onPlane(math.cos(a0) * rOuter, math.sin(a0) * rOuter, rotorOffset),
            onPlane(math.cos(a1) * rOuter, math.sin(a1) * rOuter, rotorOffset),
            onPlane(math.cos(a1) * rInner, math.sin(a1) * rInner, rotorOffset),
          ],
          color: ringColor.withValues(alpha: 0.92),
          partId: partId,
          isEmissive: true,
          isDoubleSided: true,
          depthBias: 0.004,
        ),
      );
    }

    // --- 2. ANIMATED FanRotor (center hub ~35% diameter + 9 swept blades) ---
    const bladeCount = 9;
    final rHub = radius * 0.18; // hub diameter ~36%
    final rMid = radius * 0.48;
    final rTip = radius * 0.78;
    for (var i = 0; i < bladeCount; i++) {
      final base = spinAngle + (i * 2 * math.pi / bladeCount);
      final lead0 = base;
      final leadMid = base + 0.16;
      final leadTip = base + 0.36;
      final trailTip = base + 0.60;
      final trailMid = base + 0.38;
      final trail0 = base + 0.22;

      faces.add(
        Face3D(
          vertices: [
            onPlane(math.cos(lead0) * rHub, math.sin(lead0) * rHub, rotorOffset - 0.002),
            onPlane(math.cos(leadMid) * rMid, math.sin(leadMid) * rMid, rotorOffset - 0.002),
            onPlane(math.cos(trailMid) * rMid, math.sin(trailMid) * rMid, rotorOffset - 0.002),
            onPlane(math.cos(trail0) * rHub, math.sin(trail0) * rHub, rotorOffset - 0.002),
          ],
          color: bladeColor,
          partId: partId,
          isDoubleSided: true,
          depthBias: 0.006,
        ),
      );
      faces.add(
        Face3D(
          vertices: [
            onPlane(math.cos(leadMid) * rMid, math.sin(leadMid) * rMid, rotorOffset - 0.002),
            onPlane(math.cos(leadTip) * rTip, math.sin(leadTip) * rTip, rotorOffset - 0.002),
            onPlane(math.cos(trailTip) * rTip, math.sin(trailTip) * rTip, rotorOffset - 0.002),
            onPlane(math.cos(trailMid) * rMid, math.sin(trailMid) * rMid, rotorOffset - 0.002),
          ],
          color: Color.lerp(bladeColor, Colors.white, 0.22) ?? bladeColor,
          partId: partId,
          isDoubleSided: true,
          depthBias: 0.006,
        ),
      );
    }

    // Center motor hub (~35% of fan diameter) + glowing cap
    faces.addAll(
      box(
        center: onPlane(0, 0, rotorOffset),
        size: orientedSize(diameterMeters * 0.34, diameterMeters * 0.34, 0.010),
        color: const Color(0xFF1F2733),
        partId: partId,
        depthBias: 0.008,
      ),
    );
    faces.addAll(
      box(
        center: onPlane(0, 0, rotorOffset + 0.005),
        size: orientedSize(diameterMeters * 0.16, diameterMeters * 0.16, 0.004),
        color: ringColor,
        partId: partId,
        isEmissive: true,
        depthBias: 0.010,
      ),
    );

    return faces;
  }

  /// Build detailed category-specific 3D geometry scaled to [scaleMeters].
  static List<Face3D> buildPartMesh({
    required String partId,
    required String category,
    required Vec3 center,
    required List<double> scaleMeters,
    required Map<String, double> dimensionsMm,
    required Color baseColor,
    required Color rgbAccent,
    required double fanSpinAngle,
    required bool glassVisible,
    required bool xrayMode,
  }) {
    final sx = scaleMeters[0];
    final sy = scaleMeters[1];
    final sz = scaleMeters[2];

    switch (category) {
      case 'Case':
        final faces = <Face3D>[];
        final frameCol = baseColor.withValues(alpha: xrayMode ? 0.25 : 0.88);
        faces.addAll(box(
          center: center + Vec3(0, -sy * 0.42, 0),
          size: Vec3(sx, sy * 0.16, sz),
          color: frameCol,
          partId: partId,
          wireframeOnly: xrayMode,
        ));
        faces.addAll(box(
          center: center + Vec3(0, sy * 0.47, 0),
          size: Vec3(sx, sy * 0.05, sz),
          color: frameCol,
          partId: partId,
          wireframeOnly: xrayMode,
        ));
        faces.addAll(box(
          center: center + Vec3(-sx * 0.46, 0, 0),
          size: Vec3(sx * 0.08, sy, sz),
          color: frameCol,
          partId: partId,
          wireframeOnly: xrayMode,
        ));
        faces.addAll(box(
          center: center + Vec3(sx * 0.47, 0, 0),
          size: Vec3(sx * 0.05, sy * 0.94, sz * 0.94),
          color: frameCol.withValues(alpha: 0.55),
          partId: partId,
          wireframeOnly: xrayMode,
        ));
        if (glassVisible) {
          faces.addAll(box(
            center: center + Vec3(0, 0, sz * 0.49),
            size: Vec3(sx * 0.96, sy * 0.92, 0.006),
            color: const Color(0xFF90CAF9).withValues(alpha: 0.14),
            partId: partId,
            isGlass: true,
          ));
        }
        return faces;

      case 'Motherboard':
        final faces = <Face3D>[];
        faces.addAll(box(
          center: center,
          size: Vec3(sz, sx, 0.012),
          color: baseColor,
          partId: partId,
          wireframeOnly: xrayMode,
        ));
        faces.addAll(box(
          center: center + Vec3(-sz * 0.34, sx * 0.22, 0.018),
          size: Vec3(sz * 0.22, sx * 0.36, 0.024),
          color: const Color(0xFF37474F),
          partId: partId,
        ));
        faces.addAll(box(
          center: center + Vec3(sz * 0.24, -sx * 0.24, 0.014),
          size: Vec3(sz * 0.26, sx * 0.22, 0.016),
          color: const Color(0xFF455A64),
          partId: partId,
        ));
        faces.addAll(box(
          center: center + Vec3(sz * 0.47, 0, 0.010),
          size: Vec3(0.008, sx * 0.72, 0.006),
          color: rgbAccent,
          partId: partId,
          isEmissive: true,
        ));
        return faces;

      case 'GPU':
        final faces = <Face3D>[];
        faces.addAll(box(
          center: center + Vec3(0, sy * 0.46, 0),
          size: Vec3(sx, 0.005, sz),
          color: const Color(0xFF263238),
          partId: partId,
        ));
        faces.addAll(box(
          center: center,
          size: Vec3(sx, sy * 0.85, sz),
          color: baseColor,
          partId: partId,
          wireframeOnly: xrayMode,
        ));
        faces.addAll(box(
          center: center + Vec3(0, 0, sz * 0.50),
          size: Vec3(sx * 0.86, 0.007, 0.006),
          color: const Color(0xFFD87A38),
          partId: partId,
        ));
        faces.addAll(box(
          center: center + Vec3(0, sy * 0.32, sz * 0.51),
          size: Vec3(sx * 0.50, 0.008, 0.005),
          color: rgbAccent,
          partId: partId,
          isEmissive: true,
        ));
        final gpuFanDiam = math.min(sx * 0.29, sz * 0.88);
        for (final offset in [-0.31, 0.0, 0.31]) {
          faces.addAll(
            buildFanAssembly(
              center: center + Vec3(sx * offset, -sy * 0.46, 0),
              diameterMeters: gpuFanDiam,
              thicknessMeters: 0.014,
              spinAngle: fanSpinAngle,
              frameColor: const Color(0xFF1F2733),
              bladeColor: const Color(0xFFCFD8DC),
              ringColor: rgbAccent,
              partId: partId,
              axis: 'y',
              includeHousingFrame: false,
            ),
          );
        }
        return faces;

      case 'Cooler':
        final faces = <Face3D>[];
        final isAio = sx > 0.24;
        if (isAio) {
          // AIO Pump Head on CPU + Infinity Mirror RGB ring
          faces.addAll(box(
            center: center,
            size: const Vec3(0.072, 0.072, 0.045),
            color: const Color(0xFF263238),
            partId: partId,
          ));
          faces.addAll(box(
            center: center + const Vec3(0, 0, 0.025),
            size: const Vec3(0.052, 0.052, 0.006),
            color: rgbAccent,
            partId: partId,
            isEmissive: true,
          ));
          // Radiator (27mm) + Flush 25mm Fan Stack = 52mm total
          const radThick = 0.027;
          const fanThick = 0.025;
          final radCenter = center + const Vec3(0.02, 0.14, 0.0);
          faces.addAll(box(
            center: radCenter,
            size: Vec3(sx * 0.78, radThick, 0.12),
            color: const Color(0xFF37474F),
            partId: partId,
          ));
          faces.addAll(box(
            center: center + const Vec3(0.05, 0.07, 0.01),
            size: const Vec3(0.012, 0.14, 0.012),
            color: const Color(0xFF455A64),
            partId: partId,
          ));
          faces.addAll(box(
            center: center + const Vec3(0.075, 0.07, 0.01),
            size: const Vec3(0.012, 0.14, 0.012),
            color: const Color(0xFF455A64),
            partId: partId,
          ));
          // Flush offset: (radThick + fanThick)/2 = 0.026m
          for (final dx in [-0.065, 0.065]) {
            faces.addAll(
              buildFanAssembly(
                center: radCenter + Vec3(dx, -(radThick + fanThick) * 0.5, 0),
                diameterMeters: 0.120,
                thicknessMeters: fanThick,
                spinAngle: fanSpinAngle,
                frameColor: const Color(0xFF1F2733),
                bladeColor: const Color(0xFFE2E8F0),
                ringColor: rgbAccent,
                partId: partId,
                axis: 'y',
              ),
            );
          }
        } else {
          // Tower Air Cooler: Copper coldplate + 4 copper heatpipes + 7 fins + flush 25mm fan
          faces.addAll(box(
            center: center + Vec3(0, 0, -sz * 0.42),
            size: const Vec3(0.045, 0.045, 0.012),
            color: const Color(0xFFD87A38),
            partId: partId,
          ));
          for (final py in [-0.028, -0.010, 0.010, 0.028]) {
            faces.addAll(box(
              center: center + Vec3(0, py, -sz * 0.15),
              size: Vec3(0.008, 0.008, sz * 0.65),
              color: const Color(0xFFD87A38),
              partId: partId,
            ));
          }
          for (var i = -3; i <= 3; i++) {
            faces.addAll(box(
              center: center + Vec3(0, i * (sy * 0.12), 0),
              size: Vec3(sx, sy * 0.06, sz * 0.85),
              color: const Color(0xFFB0BEC5),
              partId: partId,
              wireframeOnly: xrayMode,
            ));
          }
          const fanThick = 0.025;
          faces.addAll(
            buildFanAssembly(
              center: center + Vec3(sx * 0.5 + fanThick * 0.5 + 0.001, 0, 0),
              diameterMeters: math.min(sy * 0.82, 0.120),
              thicknessMeters: fanThick,
              spinAngle: fanSpinAngle * 1.15,
              frameColor: const Color(0xFF1F2733),
              bladeColor: const Color(0xFFE2E8F0),
              ringColor: rgbAccent,
              partId: partId,
              axis: 'x',
            ),
          );
        }
        return faces;

      case 'RAM':
        final faces = <Face3D>[];
        for (final dx in [-0.012, 0.012]) {
          faces.addAll(box(
            center: center + Vec3(dx, 0, 0),
            size: Vec3(0.007, sx * 0.85, sy),
            color: baseColor,
            partId: partId,
          ));
          faces.addAll(box(
            center: center + Vec3(dx, 0, sy * 0.54),
            size: Vec3(0.008, sx * 0.85, 0.008),
            color: rgbAccent,
            partId: partId,
            isEmissive: true,
          ));
        }
        return faces;

      case 'Fan':
        // Strict metric scaling: X/Y -> diameter_mm (120mm/140mm), Z -> thickness_mm (15/25/30mm)
        final diameterM = ((dimensionsMm['length'] ?? 120.0) / 1000.0).clamp(0.08, 0.20);
        final thicknessM = ((dimensionsMm['height'] ?? 25.0) / 1000.0).clamp(0.015, 0.038);
        return buildFanAssembly(
          center: center,
          diameterMeters: diameterM,
          thicknessMeters: thicknessM,
          spinAngle: fanSpinAngle,
          frameColor: baseColor,
          bladeColor: const Color(0xFFE2E8F0),
          ringColor: rgbAccent,
          partId: partId,
          axis: 'x',
        );

      case 'Monitor':
        final faces = <Face3D>[];
        faces.addAll(box(
          center: center + Vec3(0, sy * 0.12, 0),
          size: Vec3(sx, sy * 0.62, 0.025),
          color: const Color(0xFF1C222D),
          partId: partId,
        ));
        faces.addAll(box(
          center: center + Vec3(0, sy * 0.12, 0.016),
          size: Vec3(sx * 0.94, sy * 0.56, 0.004),
          color: Color.lerp(const Color(0xFF0D47A1), rgbAccent, 0.35)!,
          partId: partId,
          isEmissive: true,
        ));
        faces.addAll(box(
          center: center + Vec3(0, -sy * 0.25, -0.04),
          size: Vec3(0.04, sy * 0.34, 0.03),
          color: const Color(0xFF37474F),
          partId: partId,
        ));
        faces.addAll(box(
          center: center + Vec3(0, -sy * 0.42, 0),
          size: Vec3(sx * 0.38, 0.015, 0.18),
          color: const Color(0xFF37474F),
          partId: partId,
        ));
        return faces;

      case 'Keyboard':
        final faces = <Face3D>[];
        faces.addAll(box(
          center: center,
          size: Vec3(sx, sy, sz),
          color: baseColor,
          partId: partId,
        ));
        faces.addAll(box(
          center: center + Vec3(0, sy * 0.45, 0),
          size: Vec3(sx * 0.92, 0.012, sz * 0.80),
          color: rgbAccent,
          partId: partId,
          isEmissive: true,
        ));
        return faces;

      case 'Mouse':
        final faces = <Face3D>[];
        faces.addAll(box(
          center: center,
          size: Vec3(sz, sy, sx),
          color: baseColor,
          partId: partId,
        ));
        faces.addAll(box(
          center: center + Vec3(0, sy * 0.45, -sx * 0.25),
          size: const Vec3(0.008, 0.010, 0.018),
          color: rgbAccent,
          partId: partId,
          isEmissive: true,
        ));
        return faces;

      default:
        return box(
          center: center,
          size: Vec3(sx, sy, sz),
          color: baseColor,
          partId: partId,
          wireframeOnly: xrayMode,
        );
    }
  }
}
