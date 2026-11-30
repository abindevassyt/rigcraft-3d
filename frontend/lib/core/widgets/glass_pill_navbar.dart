import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import 'glass_surface.dart';

const double kPillNavbarClearance = 104.0;

class PillNavItem {
  const PillNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class GlassPillNavbar extends StatelessWidget {
  const GlassPillNavbar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.visible = true,
  });

  final List<PillNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 1.5),
      duration: AppMotion.standard,
      curve: AppMotion.enterCurve,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: AppMotion.standard,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: GlassSurface(
              tier: GlassTier.floating,
              height: 64,
              borderRadius: 999,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final tabWidth = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      // Sliding glowing active pill indicator
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 320),
                        curve: AppMotion.springCurve,
                        left: selectedIndex * tabWidth,
                        top: 0,
                        bottom: 0,
                        width: tabWidth,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: colors.accentCyan.withValues(alpha: 0.18),
                            border: Border.all(
                              color: colors.accentCyan.withValues(alpha: 0.42),
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colors.activeGlow,
                                blurRadius: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(items.length, (i) {
                          final item = items[i];
                          final active = i == selectedIndex;
                          return Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                onSelected(i);
                              },
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedScale(
                                      scale: active ? 1.12 : 1.0,
                                      duration: AppMotion.standard,
                                      curve: AppMotion.springCurve,
                                      child: Icon(
                                        active ? item.selectedIcon : item.icon,
                                        size: 22,
                                        color: active
                                            ? colors.accentCyan
                                            : colors.textSecondary,
                                      ),
                                    ),
                                    if (active) ...[
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          item.label,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
