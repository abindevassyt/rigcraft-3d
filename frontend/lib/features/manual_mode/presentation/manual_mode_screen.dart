import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai_mode/domain/ai_models.dart';
import '../../viewer_3d/domain/scene_bridge_commands.dart';
import '../../viewer_3d/presentation/scene_controller.dart';
import '../../viewer_3d/presentation/scene_viewport.dart';
import 'manual_mode_providers.dart';
import 'part_picker_sheet.dart';
import 'saved_builds_provider.dart';

const List<String> corePcSlots = <String>[
  'CPU',
  'Motherboard',
  'Cooler',
  'RAM',
  'GPU',
  'Storage',
  'PSU',
  'Case',
  'Fan',
  'OS',
];

const List<String> accessorySlots = <String>[
  'Monitor',
  'Keyboard',
  'Mouse',
  'Mousepad',
  'Headphones',
  'Speakers',
  'Microphone',
  'Webcam',
  'Monitor Arm',
  'UPS',
];

class ManualModeScreen extends ConsumerStatefulWidget {
  const ManualModeScreen({super.key});

  @override
  ConsumerState<ManualModeScreen> createState() => _ManualModeScreenState();
}

class _ManualModeScreenState extends ConsumerState<ManualModeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _mobile3dExpanded = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeBuild = ref.watch(activeBuildProvider);
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      appBar: AppBar(
        title: Text(activeBuild.buildTitle),
        actions: [
          IconButton(
            tooltip: 'Save Build',
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: () async {
              final ctrl = TextEditingController(text: activeBuild.buildTitle);
              final title = await showDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Save Build'),
                  content: TextField(
                    controller: ctrl,
                    decoration: const InputDecoration(
                      labelText: 'Build Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(ctx).pop(ctrl.text.trim()),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              );
              ctrl.dispose();
              if (title != null && title.isNotEmpty) {
                await ref.read(savedBuildsProvider.notifier).saveBuild(
                      title: title,
                      mode: 'MANUAL',
                      parts: activeBuild.selectedByCategory.values.toList(),
                      totalPrice: activeBuild.totalPrice,
                      estimatedWattage: activeBuild.estimatedWattage,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Saved "$title"!')),
                  );
                }
              }
            },
          ),
          if (!isWide)
            IconButton(
              tooltip: _mobile3dExpanded ? 'Collapse 3D' : 'Expand 3D',
              icon: Icon(
                _mobile3dExpanded ? Icons.expand_less : Icons.expand_more,
              ),
              onPressed: () {
                setState(() => _mobile3dExpanded = !_mobile3dExpanded);
              },
            ),
          IconButton(
            tooltip: 'Clear Build',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => ref.read(activeBuildProvider.notifier).clear(),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                const Expanded(
                  flex: 5,
                  child: _Embedded3DPreviewPanel(),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  flex: 6,
                  child: _WorkbenchTabs(tabController: _tabController),
                ),
              ],
            )
          : Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: _mobile3dExpanded ? 210 : 0,
                  child: _mobile3dExpanded
                      ? const _Embedded3DPreviewPanel()
                      : const SizedBox.shrink(),
                ),
                Expanded(
                  child: _WorkbenchTabs(tabController: _tabController),
                ),
              ],
            ),
      bottomNavigationBar: const _PersistentSummaryBar(),
    );
  }
}

class _Embedded3DPreviewPanel extends ConsumerWidget {
  const _Embedded3DPreviewPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeBuildProvider);
    final scene = ref.watch(sceneControllerProvider);
    final controller = ref.read(sceneControllerProvider.notifier);
    final collisions = scene.collisionPartIds;

    return Container(
      margin: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: collisions.isNotEmpty
              ? Colors.redAccent
              : Theme.of(context).colorScheme.outlineVariant,
          width: collisions.isNotEmpty ? 2 : 1,
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: SceneViewport()),
          Positioned(
            top: 8,
            left: 8,
            child: Chip(
              label: Text(
                '${active.selectedByCategory.length} mounted • ${scene.cameraMode.wireName}',
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton.filledTonal(
              tooltip: 'Toggle Chassis / Desk View',
              icon: Icon(
                scene.cameraMode == CameraMode.chassisView
                    ? Icons.desk
                    : Icons.memory,
              ),
              onPressed: () {
                controller.setCameraMode(
                  scene.cameraMode == CameraMode.chassisView
                      ? CameraMode.deskView
                      : CameraMode.chassisView,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkbenchTabs extends StatelessWidget {
  const _WorkbenchTabs({required this.tabController});

  final TabController tabController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: tabController,
          tabs: const [
            Tab(icon: Icon(Icons.memory), text: 'Core PC'),
            Tab(icon: Icon(Icons.devices_other), text: 'Accessories'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: const [
              SlotListView(slots: corePcSlots),
              SlotListView(slots: accessorySlots),
            ],
          ),
        ),
      ],
    );
  }
}

class SlotListView extends ConsumerWidget {
  const SlotListView({super.key, required this.slots});

  final List<String> slots;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeBuildProvider);
    final validation = ref.watch(buildValidationProvider).valueOrNull;
    final collisionIds =
        validation?.collisionPartIds.toSet() ?? const <String>{};

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: slots.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, idx) {
        final slotName = slots[idx];
        final AIReasoningPart? selected = active.selectedByCategory[slotName];
        final hasCollision =
            selected != null && collisionIds.contains(selected.partId);

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: hasCollision
                  ? Colors.red.withValues(alpha: 0.2)
                  : selected != null
                      ? Colors.green.withValues(alpha: 0.2)
                      : null,
              child: Icon(
                selected == null
                    ? Icons.add
                    : hasCollision
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline,
                color: hasCollision
                    ? Colors.redAccent
                    : selected != null
                        ? Colors.greenAccent
                        : null,
              ),
            ),
            title: Text(slotName),
            subtitle: selected == null
                ? const Text('Tap to select part')
                : Text(
                    '${selected.brand} ${selected.modelName} • '
                    '\$${selected.price.toStringAsFixed(2)} • ${selected.tdpWatts}W',
                  ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected != null)
                  IconButton(
                    tooltip: 'Remove $slotName',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      ref
                          .read(activeBuildProvider.notifier)
                          .removeCategory(slotName);
                    },
                  ),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => PartPickerSheet(category: slotName),
              );
            },
          ),
        );
      },
    );
  }
}

class _PersistentSummaryBar extends ConsumerWidget {
  const _PersistentSummaryBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeBuildProvider);
    final validationAsync = ref.watch(buildValidationProvider);
    final validation = validationAsync.valueOrNull;

    final status = validation?.status ?? 'VALID';
    final estWatts = validation?.estimatedWattage ?? active.estimatedWattage;
    final psuWatts = active.psuCapacityWatts;
    final totalPrice = validation?.totalPrice ?? active.totalPrice;

    final Color badgeColor = switch (status) {
      'ERROR' => Colors.redAccent,
      'WARNING' => Colors.amber,
      _ => Colors.green,
    };

    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '\$${totalPrice.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    psuWatts > 0
                        ? '$estWatts W / $psuWatts W PSU'
                        : '$estWatts W Est. Draw',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const Spacer(),
              ActionChip(
                avatar: Icon(
                  status == 'VALID' ? Icons.verified : Icons.warning_amber,
                  color: badgeColor,
                  size: 18,
                ),
                label: Text(status),
                onPressed: () {
                  if (validation == null) return;
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Compatibility: $status'),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (validation.errors.isEmpty &&
                                validation.warnings.isEmpty)
                              const Text('All selected parts are compatible!'),
                            ...validation.errors.map(
                              (e) => Text(
                                '• ERROR: $e',
                                style: const TextStyle(color: Colors.redAccent),
                              ),
                            ),
                            ...validation.warnings.map(
                              (w) => Text(
                                '• WARNING: $w',
                                style: const TextStyle(color: Colors.amber),
                              ),
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
