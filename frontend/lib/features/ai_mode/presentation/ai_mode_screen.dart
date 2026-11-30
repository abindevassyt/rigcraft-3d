import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../manual_mode/presentation/manual_mode_providers.dart';
import '../../manual_mode/presentation/saved_builds_provider.dart';
import '../domain/ai_models.dart';
import 'ai_mode_providers.dart';

const _pillarTitles = <String>[
  '1. Budget & Region',
  '2. Workloads',
  '3. Form Factor & Aesthetics',
  '4. Performance & Future',
  '5. Desk & Accessories',
];

class AiModeScreen extends ConsumerWidget {
  const AiModeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wizard = ref.watch(aiWizardProvider);
    final notifier = ref.read(aiWizardProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('RigCraft 3D — AI Builder'),
        actions: [
          if (wizard.result != null)
            TextButton.icon(
              onPressed: () => notifier.updateAnswers(wizard.answers),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Answers'),
            ),
          IconButton(
            tooltip: 'Reset Questionnaire',
            icon: const Icon(Icons.restart_alt),
            onPressed: notifier.resetWizard,
          ),
        ],
      ),
      body: wizard.isGenerating
          ? const _GeneratingLoadingView()
          : wizard.result != null
              ? _TieredResultsView(result: wizard.result!)
              : _QuestionnaireWizard(wizard: wizard),
    );
  }
}

class _GeneratingLoadingView extends StatelessWidget {
  const _GeneratingLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Allocating budget, querying real SKUs & verifying compatibility...'),
        ],
      ),
    );
  }
}

class _QuestionnaireWizard extends ConsumerWidget {
  const _QuestionnaireWizard({required this.wizard});

  final AiWizardState wizard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(aiWizardProvider.notifier);
    final pillar = wizard.currentPillar;

    return Column(
      children: [
        LinearProgressIndicator(value: (pillar + 1) / _pillarTitles.length),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_pillarTitles.length, (i) {
                final selected = i == pillar;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_pillarTitles[i]),
                    selected: selected,
                    onSelected: (_) => notifier.setPillar(i),
                  ),
                );
              }),
            ),
          ),
        ),
        if (wizard.errorMessage != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: MaterialBanner(
              content: Text(wizard.errorMessage!),
              actions: [
                TextButton(
                  onPressed: notifier.submit,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: SingleChildScrollView(
              key: ValueKey(pillar),
              padding: const EdgeInsets.all(16),
              child: _buildPillarContent(context, ref, pillar, wizard.answers),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (pillar > 0)
                  OutlinedButton(
                    onPressed: () => notifier.setPillar(pillar - 1),
                    child: const Text('Back'),
                  ),
                const Spacer(),
                if (pillar < _pillarTitles.length - 1)
                  FilledButton(
                    onPressed: () => notifier.setPillar(pillar + 1),
                    child: const Text('Next Pillar'),
                  )
                else
                  FilledButton.icon(
                    onPressed: notifier.submit,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generate 3 Builds'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPillarContent(
    BuildContext context,
    WidgetRef ref,
    int pillar,
    AIQuestionnaireAnswers a,
  ) {
    final notifier = ref.read(aiWizardProvider.notifier);

    switch (pillar) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Q1. Total Budget: \$${a.totalBudget.round()} ${a.currency}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: a.totalBudget.clamp(500, 10000),
              min: 500,
              max: 10000,
              divisions: 95,
              label: '\$${a.totalBudget.round()}',
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(totalBudget: v)),
            ),
            SwitchListTile(
              title: const Text('Q2. Strict Budget Ceiling'),
              value: a.strictBudget,
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(strictBudget: v)),
            ),
            const SizedBox(height: 12),
            const Text('Q3. Budget Split (Tower vs. Peripherals)'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['tower_heavy', 'balanced', 'peripheral_heavy']
                  .map(
                    (split) => ChoiceChip(
                      label: Text(split.replaceAll('_', ' ')),
                      selected: a.budgetSplitPreference == split,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(budgetSplitPreference: split),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Q4. Primary Workload'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['gaming', 'editing_3d', 'dev_ai', 'productivity']
                  .map(
                    (w) => ChoiceChip(
                      label: Text(w),
                      selected: a.primaryWorkload == w,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(primaryWorkload: w),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            const Text('Q5. Target Resolution'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['1080p', '1440p', '4K']
                  .map(
                    (r) => ChoiceChip(
                      label: Text(r),
                      selected: a.targetResolution == r,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(targetResolution: r),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            Text('Q6. Target FPS: ${a.targetFps} FPS'),
            Slider(
              value: a.targetFps.toDouble().clamp(60, 240),
              min: 60,
              max: 240,
              divisions: 6,
              label: '${a.targetFps}',
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(targetFps: v.round())),
            ),
            SwitchListTile(
              title: const Text('Q8. Heavy Multitasking / Streaming'),
              value: a.multitaskingHeavy,
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(multitaskingHeavy: v)),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Q9. Case Form Factor'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Full Tower', 'Mid Tower', 'Mini-ITX']
                  .map(
                    (c) => ChoiceChip(
                      label: Text(c),
                      selected: a.caseSize == c,
                      onSelected: (_) =>
                          notifier.updateAnswers(a.copyWith(caseSize: c)),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            const Text('Q10. Color Theme'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['All-Black', 'All-White', 'Dual-Tone']
                  .map(
                    (c) => ChoiceChip(
                      label: Text(c),
                      selected: a.colorTheme == c,
                      onSelected: (_) =>
                          notifier.updateAnswers(a.copyWith(colorTheme: c)),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            const Text('Q11. RGB Lighting Preference'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['None', 'Subtle', 'Full ARGB']
                  .map(
                    (r) => ChoiceChip(
                      label: Text(r),
                      selected: a.rgbPreference == r,
                      onSelected: (_) =>
                          notifier.updateAnswers(a.copyWith(rgbPreference: r)),
                    ),
                  )
                  .toList(),
            ),
            SwitchListTile(
              title: const Text('Q12. Tempered Glass Side Panel'),
              value: a.glassPanel,
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(glassPanel: v)),
            ),
            const SizedBox(height: 8),
            const Text('Q13. Acoustic Priority'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Silent', 'Balanced', 'Max Airflow']
                  .map(
                    (ac) => ChoiceChip(
                      label: Text(ac),
                      selected: a.acousticPriority == ac,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(acousticPriority: ac),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Q14. Storage Capacity: ${a.storageTb} TB'),
            Slider(
              value: a.storageTb.toDouble().clamp(1, 8),
              min: 1,
              max: 8,
              divisions: 7,
              label: '${a.storageTb} TB',
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(storageTb: v.round())),
            ),
            SwitchListTile(
              title: const Text('Q15. Built-in Wi-Fi & Bluetooth'),
              value: a.wifiBluetoothRequired,
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(wifiBluetoothRequired: v)),
            ),
            SwitchListTile(
              title: const Text('Q16. CPU/GPU Overclocking Interest'),
              value: a.overclockingInterest,
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(overclockingInterest: v)),
            ),
            Text('Q17. Upgrade Horizon: ${a.upgradeHorizonYears} years'),
            Slider(
              value: a.upgradeHorizonYears.toDouble().clamp(2, 7),
              min: 2,
              max: 7,
              divisions: 5,
              label: '${a.upgradeHorizonYears} yrs',
              onChanged: (v) => notifier.updateAnswers(
                a.copyWith(upgradeHorizonYears: v.round()),
              ),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Q19. Desk Width: ${a.deskWidthCm} cm × Depth: ${a.deskDepthCm} cm'),
            Slider(
              value: a.deskWidthCm.toDouble().clamp(80, 240),
              min: 80,
              max: 240,
              divisions: 16,
              label: '${a.deskWidthCm} cm',
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(deskWidthCm: v.round())),
            ),
            const SizedBox(height: 8),
            const Text('Q20. Monitor Panel & Layout'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Any', 'IPS', 'OLED', 'VA']
                  .map(
                    (p) => ChoiceChip(
                      label: Text(p),
                      selected: a.monitorPanelType == p,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(monitorPanelType: p),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            const Text('Q21. Keyboard Layout & Switch Feel'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['60%', '75%', 'TKL', 'Full']
                  .map(
                    (k) => ChoiceChip(
                      label: Text(k),
                      selected: a.keyboardLayout == k,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(keyboardLayout: k),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Linear', 'Tactile', 'Clicky']
                  .map(
                    (s) => ChoiceChip(
                      label: Text(s),
                      selected: a.keyboardSwitchFeel == s,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(keyboardSwitchFeel: s),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            const Text('Q23. Audio Preference'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                'Open-Back Headphones',
                'Headset',
                'Desktop Speakers',
                'None',
              ]
                  .map(
                    (au) => ChoiceChip(
                      label: Text(au),
                      selected: a.audioPreference == au,
                      onSelected: (_) => notifier.updateAnswers(
                        a.copyWith(audioPreference: au),
                      ),
                    ),
                  )
                  .toList(),
            ),
            SwitchListTile(
              title: const Text('Q24. Webcam / Streaming Mic Needed'),
              value: a.webcamMicNeeded,
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(webcamMicNeeded: v)),
            ),
            SwitchListTile(
              title: const Text('Q25. UPS / Power Backup Needed'),
              value: a.upsNeeded,
              onChanged: (v) =>
                  notifier.updateAnswers(a.copyWith(upsNeeded: v)),
            ),
          ],
        );
    }
  }
}

class _TieredResultsView extends ConsumerWidget {
  const _TieredResultsView({required this.result});

  final AIGenerateResponse result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.of(context).size.width >= 960;

    if (isWide) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: result.builds
              .map(
                (tier) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _TierCard(tier: tier),
                  ),
                ),
              )
              .toList(),
        ),
      );
    }

    return PageView.builder(
      controller: PageController(viewportFraction: 0.92),
      itemCount: result.builds.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.all(8),
        child: _TierCard(tier: result.builds[index]),
      ),
    );
  }
}

class _TierCard extends ConsumerWidget {
  const _TierCard({required this.tier});

  final TieredBuildOption tier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tier.tierName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(tier.tagline),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(label: Text('\$${tier.totalPrice.toStringAsFixed(2)}')),
                    Chip(label: Text('${tier.estimatedWattage}W Peak')),
                    Chip(label: Text(tier.workloadBadge)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: tier.parts.length,
              itemBuilder: (context, idx) {
                final part = tier.parts[idx];
                return ExpansionTile(
                  title: Text('${part.category}: ${part.brand} ${part.modelName}'),
                  subtitle: Text('\$${part.price.toStringAsFixed(2)} • ${part.tdpWatts}W'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(part.reasoning),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(savedBuildsProvider.notifier).saveBuild(
                          title: 'AI ${tier.tierName}',
                          mode: 'AI',
                          parts: tier.parts,
                          totalPrice: tier.totalPrice,
                          estimatedWattage: tier.estimatedWattage,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Saved "AI ${tier.tierName}"!')),
                      );
                    }
                  },
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Save'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(activeBuildProvider.notifier).loadFromAiTier(tier);
                    context.push('/viewer');
                  },
                  icon: const Icon(Icons.view_in_ar),
                  label: const Text('View in 3D'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(activeBuildProvider.notifier).loadFromAiTier(tier);
                    context.push('/manual');
                  },
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('Swap & Edit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
