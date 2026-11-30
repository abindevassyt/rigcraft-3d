import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_pill_navbar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../viewer_3d/data/asset_cache_service.dart';
import 'settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final currentTheme = ref.watch(themeModeProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          kPillNavbarClearance + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: Text('${auth.username} (${auth.role})'),
            subtitle: Text(auth.isAuthenticated ? auth.email : 'Guest Mode (1 AI trial)'),
            trailing: FilledButton.tonal(
              onPressed: () => context.push('/auth'),
              child: Text(auth.isAuthenticated ? 'Account' : 'Sign In'),
            ),
          ),
          const Divider(),
          _sectionHeader(context, '3D Engine & Graphics'),
          ListTile(
            title: const Text('Render Quality'),
            trailing: DropdownButton<String>(
              value: s.renderQuality,
              items: const ['Low', 'Med', 'High']
                  .map((q) => DropdownMenuItem(value: q, child: Text(q)))
                  .toList(),
              onChanged: (v) {
                if (v != null) notifier.update(s.copyWith(renderQuality: v));
              },
            ),
          ),
          ListTile(
            title: const Text('Frame Rate Cap'),
            trailing: DropdownButton<int>(
              value: s.fpsCap,
              items: const [30, 60, 120]
                  .map((f) => DropdownMenuItem(value: f, child: Text('$f FPS')))
                  .toList(),
              onChanged: (v) {
                if (v != null) notifier.update(s.copyWith(fpsCap: v));
              },
            ),
          ),
          SwitchListTile(
            title: const Text('Local .glb Asset Cache (Max 500MB)'),
            value: s.localGlbCacheEnabled,
            onChanged: (v) =>
                notifier.update(s.copyWith(localGlbCacheEnabled: v)),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () async {
                await ref.read(assetCacheServiceProvider).clearCache();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('3D .glb asset cache cleared.')),
                  );
                }
              },
              icon: const Icon(Icons.cleaning_services_outlined),
              label: const Text('Clear 3D Cache'),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Default 3D View'),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Chassis', label: Text('Chassis')),
              ButtonSegment(value: 'Desk', label: Text('Desk')),
            ],
            selected: {s.defaultView},
            onSelectionChanged: (sel) =>
                notifier.update(s.copyWith(defaultView: sel.first)),
          ),
          const Divider(),
          _sectionHeader(context, 'Regional & Commerce'),
          ListTile(
            title: const Text('Country / Currency'),
            trailing: DropdownButton<String>(
              value: s.currency,
              items: const ['USD', 'INR', 'EUR', 'GBP']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) notifier.update(s.copyWith(currency: v));
              },
            ),
          ),
          SwitchListTile(
            title: const Text('Include Estimated Tax / GST'),
            value: s.includeTax,
            onChanged: (v) => notifier.update(s.copyWith(includeTax: v)),
          ),
          const Divider(),
          _sectionHeader(context, 'Builder & Compatibility'),
          SwitchListTile(
            title: const Text('Strict Compatibility Mode'),
            subtitle: const Text('Block builds with clearance or power errors'),
            value: s.strictCompatibility,
            onChanged: (v) =>
                notifier.update(s.copyWith(strictCompatibility: v)),
          ),
          SwitchListTile(
            title: const Text('Metric Units (mm / °C / g)'),
            value: s.useMetricUnits,
            onChanged: (v) => notifier.update(s.copyWith(useMetricUnits: v)),
          ),
          ListTile(
            title: const Text('PSU Headroom Buffer'),
            trailing: DropdownButton<int>(
              value: [20, 30, 40].contains(s.psuHeadroomPercent)
                  ? s.psuHeadroomPercent
                  : 20,
              items: const [20, 30, 40]
                  .map((p) => DropdownMenuItem(value: p, child: Text('$p%')))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  notifier.update(s.copyWith(psuHeadroomPercent: v));
                }
              },
            ),
          ),
          const Divider(),
          _sectionHeader(context, 'AI & Accessibility'),
          const SizedBox(height: 8),
          const Text('AI Explanation Tone'),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'beginner', label: Text('Beginner')),
              ButtonSegment(value: 'enthusiast', label: Text('Enthusiast')),
            ],
            selected: {s.aiTone},
            onSelectionChanged: (sel) =>
                notifier.update(s.copyWith(aiTone: sel.first)),
          ),
          const SizedBox(height: 8),
          const Text('Appearance Theme'),
          const SizedBox(height: 8),
          SegmentedButton<AppThemeMode>(
            segments: const [
              ButtonSegment(value: AppThemeMode.light, label: Text('Light')),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark')),
              ButtonSegment(value: AppThemeMode.amoled, label: Text('AMOLED')),
            ],
            selected: {currentTheme},
            onSelectionChanged: (selection) =>
                notifier.setThemeMode(selection.first),
          ),
          SwitchListTile(
            title: const Text('Reduced Motion'),
            value: s.reducedMotion,
            onChanged: (v) => notifier.update(s.copyWith(reducedMotion: v)),
          ),
          SwitchListTile(
            title: const Text('Colorblind-Safe Compatibility Badges'),
            value: s.colorblindSafeBadges,
            onChanged: (v) =>
                notifier.update(s.copyWith(colorblindSafeBadges: v)),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
