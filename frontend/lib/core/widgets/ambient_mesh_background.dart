import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/presentation/settings_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';

class AmbientMeshBackground extends ConsumerStatefulWidget {
  const AmbientMeshBackground({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AmbientMeshBackground> createState() =>
      _AmbientMeshBackgroundState();
}

class _AmbientMeshBackgroundState extends ConsumerState<AmbientMeshBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.ambient,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final reducedMotion = ref.watch(
          appSettingsProvider.select((s) => s.reducedMotion),
        ) ||
        MediaQuery.of(context).disableAnimations;

    return ColoredBox(
      color: colors.canvasBg,
      child: Stack(
        children: [
          if (reducedMotion)
            _buildStaticOrbs(colors)
          else
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                final dx = math.sin(t * math.pi) * 32;
                final dy = math.cos(t * math.pi) * 24;
                return Stack(
                  children: [
                    Positioned(
                      top: -110 + dy,
                      left: -70 + dx,
                      child: _AmbientOrb(color: colors.orbCyan, size: 340),
                    ),
                    Positioned(
                      bottom: -120 - dy,
                      right: -80 - dx,
                      child: _AmbientOrb(color: colors.orbViolet, size: 380),
                    ),
                  ],
                );
              },
            ),
          widget.child,
        ],
      ),
    );
  }

  Widget _buildStaticOrbs(AppColors colors) {
    return Stack(
      children: [
        Positioned(
          top: -110,
          left: -70,
          child: _AmbientOrb(color: colors.orbCyan, size: 340),
        ),
        Positioned(
          bottom: -120,
          right: -80,
          child: _AmbientOrb(color: colors.orbViolet, size: 380),
        ),
      ],
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
