import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/ambient_mesh_background.dart';
import '../../../core/widgets/bouncy_tap.dart';
import '../../../core/widgets/glass_pill_navbar.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../ai_mode/domain/ai_models.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../manual_mode/presentation/manual_mode_providers.dart';
import '../../manual_mode/presentation/saved_builds_provider.dart';

class PcNewsArticle {
  const PcNewsArticle({
    required this.title,
    required this.source,
    required this.category,
    required this.summary,
    required this.publishedAt,
  });

  final String title;
  final String source;
  final String category;
  final String summary;
  final String publishedAt;

  factory PcNewsArticle.fromJson(Map<String, dynamic> json) {
    return PcNewsArticle(
      title: json['title'] as String? ?? '',
      source: json['source'] as String? ?? 'PC News',
      category: json['category'] as String? ?? 'Hardware',
      summary: json['summary'] as String? ?? '',
      publishedAt: json['published_at'] as String? ?? '',
    );
  }
}

const _fallbackNews = <PcNewsArticle>[
  PcNewsArticle(
    title: 'PCIe 5.0 GPUs & 12V-2x6 Power Connector Guidelines',
    source: 'RigCraft Hardware Digest',
    category: 'GPU',
    summary:
        'How to size ATX 3.0/3.1 PSUs and verify chassis GPU clearance before upgrading.',
    publishedAt: 'Today',
  ),
  PcNewsArticle(
    title: 'DDR5-6000 CL30 Remains the Sweet Spot for AM5 Gaming Rigs',
    source: 'RigCraft Hardware Digest',
    category: 'CPU & RAM',
    summary:
        'Dual-channel 6000 MT/s kits maximize 3D V-Cache gaming frame rates.',
    publishedAt: 'Yesterday',
  ),
  PcNewsArticle(
    title: 'QD-OLED 240Hz Ultrawides Drop Below \$800 for Battlestations',
    source: 'RigCraft Peripherals',
    category: 'Monitors',
    summary:
        'Verify DisplayPort 1.4 DSC and HDMI 2.1 outputs on your GPU for full refresh rate.',
    publishedAt: 'This Week',
  ),
];

final pcNewsProvider = FutureProvider<List<PcNewsArticle>>((ref) async {
  try {
    final api = ref.watch(apiClientProvider);
    final resp = await api.dio.get<List<dynamic>>('/news');
    final items = (resp.data ?? const [])
        .map((e) => PcNewsArticle.fromJson(e as Map<String, dynamic>))
        .toList();
    return items.isNotEmpty ? items : _fallbackNews;
  } catch (_) {
    return _fallbackNews;
  }
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showBuildModeSelector(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose How to Build Your PC',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pick guided AI recommendations or full component-by-component control.',
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.auto_awesome),
                    ),
                    title: const Text('AI Mode (Guided 25-Question Builder)'),
                    subtitle: const Text(
                      'Answer 25 quick questions and get 3 compatibility-verified tiered builds.',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      context.push('/ai');
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.build),
                    ),
                    title: const Text('Manual Mode (Enthusiast Workbench)'),
                    subtitle: const Text(
                      'Pick every CPU, GPU, Case & peripheral with live 3D assembly & checks.',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      context.push('/manual');
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final savedBuilds = ref.watch(savedBuildsProvider);
    final newsAsync = ref.watch(pcNewsProvider);

    final colors = AppColors.of(context);
    return AmbientMeshBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'RigCraft 3D',
            style: AppTypography.displayHeading.copyWith(fontSize: 22),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                avatar: Icon(
                  auth.isAuthenticated ? Icons.verified_user : Icons.login,
                  size: 18,
                  color: colors.accentCyan,
                ),
                label: Text(
                  auth.isAuthenticated ? auth.username : 'Login / Sign Up',
                ),
                onPressed: () => context.push('/auth'),
              ),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async => ref.invalidate(pcNewsProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              kPillNavbarClearance,
            ),
            children: [
              // Hero CTA: Build a PC (Obsidian Glass + Animated Entrance)
              TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                tween: Tween<double>(begin: 0.0, end: 1.0),
                builder: (context, val, child) => Opacity(
                  opacity: val,
                  child: Transform.translate(
                    offset: Offset(0, 16 * (1 - val)),
                    child: child,
                  ),
                ),
                child: GlassSurface(
                  tier: GlassTier.panel,
                  padding: const EdgeInsets.all(22),
                  borderColor: colors.accentCyan.withValues(alpha: 0.4),
                  glowColor: colors.accentCyan,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Design Your Dream PC & Battlestation',
                        style: AppTypography.displayHeading.copyWith(
                          fontSize: 22,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Real-time 3D assembly, deterministic compatibility checks, and full peripheral sizing.',
                        style: TextStyle(color: colors.textSecondary),
                      ),
                      const SizedBox(height: 18),
                      BouncyTap(
                        child: FilledButton.icon(
                          onPressed: () => _showBuildModeSelector(context),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Build a PC'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // Saved Builds Section
            Row(
              children: [
                Text(
                  'Your Saved Builds (${savedBuilds.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (savedBuilds.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No saved builds yet. Create a build in AI Mode or Manual Mode and tap Save!',
                  ),
                ),
              )
            else
              SizedBox(
                height: 145,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: savedBuilds.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, idx) {
                    final b = savedBuilds[idx];
                    return SizedBox(
                      width: 240,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${b.mode} • \$${b.totalPrice.toStringAsFixed(2)} • ${b.estimatedWattage}W',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const Spacer(),
                              Row(
                                children: [
                                  FilledButton.tonal(
                                    onPressed: () {
                                      ref
                                          .read(activeBuildProvider.notifier)
                                          .loadFromAiTier(
                                            TieredBuildOption(
                                              tierName: b.title,
                                              tagline: '',
                                              workloadBadge: b.mode,
                                              totalPrice: b.totalPrice,
                                              estimatedWattage:
                                                  b.estimatedWattage,
                                              recommendedPsuWattage:
                                                  (b.estimatedWattage * 1.25)
                                                      .ceil(),
                                              parts: b.parts,
                                              compatibilityStatus: 'VALID',
                                              anchorMap: const {},
                                            ),
                                          );
                                      context.push('/manual');
                                    },
                                    child: const Text('Open'),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Delete saved build',
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => ref
                                        .read(savedBuildsProvider.notifier)
                                        .deleteBuild(b.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 24),

            // Current PC & Hardware News
            Row(
              children: [
                Text(
                  'Latest PC & Hardware News',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Refresh News',
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.invalidate(pcNewsProvider),
                ),
              ],
            ),
            const SizedBox(height: 8),
            newsAsync.when(
              data: (articles) => Column(
                children: articles
                    .map(
                      (a) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              a.category.isNotEmpty ? a.category[0] : 'N',
                            ),
                          ),
                          title: Text(a.title),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.summary),
                                const SizedBox(height: 4),
                                Text(
                                  '${a.source} • ${a.publishedAt}',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
