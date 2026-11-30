import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/widgets/glass_pill_navbar.dart';
import '../../ai_mode/domain/ai_models.dart';
import '../../manual_mode/presentation/manual_mode_providers.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  final TextEditingController _gpuCtrl = TextEditingController();
  double? _maxBudget;
  Future<List<Map<String, dynamic>>>? _buildsFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _gpuCtrl.dispose();
    super.dispose();
  }

  void _load() {
    final api = ref.read(apiClientProvider);
    setState(() {
      _buildsFuture = api.dio
          .get<List<dynamic>>(
            '/community/builds',
            queryParameters: {
              if (_maxBudget != null) 'max_budget': _maxBudget,
              if (_gpuCtrl.text.trim().isNotEmpty)
                'gpu_query': _gpuCtrl.text.trim(),
            },
          )
          .then((r) => (r.data ?? const []).cast<Map<String, dynamic>>());
    });
  }

  void _cloneToManual(Map<String, dynamic> build) {
    final notifier = ref.read(activeBuildProvider.notifier);
    notifier.clear();
    final parts = (build['selected_parts'] as List<dynamic>? ?? const []) +
        (build['selected_accessories'] as List<dynamic>? ?? const []);
    for (final raw in parts) {
      final m = raw as Map<String, dynamic>;
      notifier.setPart(
        AIReasoningPart(
          partId: (m['part_id'] ?? m['id'] ?? '').toString(),
          category: (m['category'] ?? 'CPU').toString(),
          brand: (m['brand'] ?? '').toString(),
          modelName: (m['model_name'] ?? '').toString(),
          price: (m['price'] as num?)?.toDouble() ?? 0.0,
          tdpWatts: (m['tdp_watts'] as num?)?.toInt() ?? 0,
          color: (m['color'] ?? 'Black').toString(),
          dimensionsMm: const {},
          reasoning: 'Cloned from Community Hub',
          anchorSlot: '',
        ),
      );
    }
    context.go('/manual');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Hub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _gpuCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Filter by GPU (e.g. RTX 4080)...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _load(),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<double?>(
                  value: _maxBudget,
                  hint: const Text('Budget'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Any \$')),
                    DropdownMenuItem(value: 1500, child: Text('<= \$1,500')),
                    DropdownMenuItem(value: 2500, child: Text('<= \$2,500')),
                    DropdownMenuItem(value: 4000, child: Text('<= \$4,000')),
                  ],
                  onChanged: (v) {
                    _maxBudget = v;
                    _load();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _buildsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Community feed unavailable: ${snapshot.error}'),
                    ),
                  );
                }
                final builds = snapshot.data ?? const [];
                if (builds.isEmpty) {
                  return const Center(
                    child: Text('No public community builds match your filters yet.'),
                  );
                }
                return ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    12,
                    12,
                    kPillNavbarClearance + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: builds.length,
                  itemBuilder: (context, idx) {
                    final b = builds[idx];
                    final id = b['id'].toString();
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b['title']?.toString() ?? 'Untitled Build',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                Chip(label: Text('\$${b['total_price']}')),
                                Chip(label: Text('${b['estimated_wattage']}W')),
                                Chip(label: Text('▲ ${b['likes_count'] ?? 0}')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    await ref
                                        .read(apiClientProvider)
                                        .dio
                                        .post('/community/builds/$id/upvote');
                                    _load();
                                  },
                                  icon: const Icon(Icons.thumb_up_outlined),
                                  label: const Text('Upvote'),
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: () => _cloneToManual(b),
                                  icon: const Icon(Icons.copy_all),
                                  label: const Text('Clone to Manual'),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (fmt) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'BOM export ready: /api/v1/builds/$id/export?format=$fmt',
                                        ),
                                      ),
                                    );
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 'pdf', child: Text('Export PDF')),
                                    PopupMenuItem(value: 'csv', child: Text('Export CSV')),
                                    PopupMenuItem(
                                      value: 'markdown',
                                      child: Text('Export Reddit Markdown'),
                                    ),
                                  ],
                                  child: const Chip(
                                    avatar: Icon(Icons.download, size: 18),
                                    label: Text('Export BOM'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
