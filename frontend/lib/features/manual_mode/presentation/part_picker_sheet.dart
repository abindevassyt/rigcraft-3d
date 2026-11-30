import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/catalog_repository.dart';
import 'compare_parts_sheet.dart';
import 'manual_mode_providers.dart';

class PartPickerSheet extends ConsumerStatefulWidget {
  const PartPickerSheet({
    super.key,
    required this.category,
  });

  final String category;

  @override
  ConsumerState<PartPickerSheet> createState() => _PartPickerSheetState();
}

class _PartPickerSheetState extends ConsumerState<PartPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Set<String> _compareIds = <String>{};
  String _sortBy = 'price';
  String _sortOrder = 'asc';
  Future<List<CatalogPartDto>>? _futureParts;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    final repo = ref.read(catalogRepositoryProvider);
    setState(() {
      _futureParts = repo.fetchParts(
        category: widget.category,
        query: _searchCtrl.text,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
      );
    });
  }

  bool _isLocallyCompatible(CatalogPartDto part) {
    final active = ref.read(activeBuildProvider).selectedByCategory;
    final cpu = active['CPU'];
    final mobo = active['Motherboard'];
    final pcCase = active['Case'];

    if (widget.category == 'Motherboard' && cpu != null) {
      final cpuSock = cpu.specs['socket'];
      final moboSock = part.specs['socket'];
      if (cpuSock != null && moboSock != null && cpuSock != moboSock) {
        return false;
      }
    }
    if (widget.category == 'RAM' && mobo != null) {
      final moboRam = mobo.specs['ram_type'];
      final ramType = part.specs['ram_type'];
      if (moboRam != null && ramType != null && moboRam != ramType) {
        return false;
      }
    }
    if (widget.category == 'GPU' && pcCase != null) {
      final maxLen = (pcCase.specs['max_gpu_length_mm'] as num?)?.toDouble();
      final gpuLen = part.dimensionsMm['length'];
      if (maxLen != null && gpuLen != null && gpuLen > maxLen) {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final strictFilter = ref.watch(strictCompatibilityFilterProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Text(
                    'Select ${widget.category}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  if (_compareIds.isNotEmpty)
                    FilledButton.tonalIcon(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => ComparePartsSheet(
                            partIds: _compareIds.toList(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.compare_arrows),
                      label: Text('Compare (${_compareIds.length}/4)'),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search ${widget.category}...',
                        prefixIcon: const Icon(Icons.search),
                        isDense: true,
                        border: const OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _reload(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: '$_sortBy:$_sortOrder',
                    items: const [
                      DropdownMenuItem(value: 'price:asc', child: Text('Price ↑')),
                      DropdownMenuItem(value: 'price:desc', child: Text('Price ↓')),
                      DropdownMenuItem(value: 'release_year:desc', child: Text('Newest')),
                      DropdownMenuItem(value: 'tdp_watts:asc', child: Text('Low TDP')),
                    ],
                    onChanged: (val) {
                      if (val == null) return;
                      final split = val.split(':');
                      _sortBy = split[0];
                      _sortOrder = split[1];
                      _reload();
                    },
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Strict Compatibility Filter'),
              subtitle: const Text('Hide parts incompatible with current build'),
              value: strictFilter,
              onChanged: (v) {
                ref.read(strictCompatibilityFilterProvider.notifier).state = v;
              },
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<CatalogPartDto>>(
                future: _futureParts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text('Failed to load parts: ${snapshot.error}'),
                      ),
                    );
                  }
                  var items = snapshot.data ?? const <CatalogPartDto>[];
                  if (strictFilter) {
                    items = items.where(_isLocallyCompatible).toList();
                  }
                  if (items.isEmpty) {
                    return const Center(
                      child: Text('No matching parts found.'),
                    );
                  }
                  return ListView.separated(
                    controller: scrollController,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final part = items[idx];
                      final isChecked = _compareIds.contains(part.id);
                      final compatible = _isLocallyCompatible(part);
                      return ListTile(
                        leading: Checkbox(
                          value: isChecked,
                          onChanged: (checked) {
                            setState(() {
                              if (checked == true && _compareIds.length < 4) {
                                _compareIds.add(part.id);
                              } else {
                                _compareIds.remove(part.id);
                              }
                            });
                          },
                        ),
                        title: Text('${part.brand} ${part.modelName}'),
                        subtitle: Text(
                          '\$${part.bestPrice.toStringAsFixed(2)} • ${part.tdpWatts}W • ${part.color}'
                          '${compatible ? '' : ' • ⚠ Potential Conflict'}',
                        ),
                        trailing: FilledButton(
                          onPressed: () {
                            ref
                                .read(activeBuildProvider.notifier)
                                .setPart(part.toReasoningPart());
                            Navigator.of(context).pop();
                          },
                          child: const Text('Select'),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
