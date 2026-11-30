import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'manual_mode_providers.dart';

class ComparePartsSheet extends ConsumerWidget {
  const ComparePartsSheet({super.key, required this.partIds});

  final List<String> partIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(catalogRepositoryProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return FutureBuilder<Map<String, dynamic>>(
          future: repo.compareParts(partIds),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Comparison unavailable: ${snapshot.error}'),
                ),
              );
            }

            final data = snapshot.data ?? const {};
            final parts = (data['parts'] as List<dynamic>? ?? const [])
                .cast<Map<String, dynamic>>();
            final matrix = (data['matrix'] as List<dynamic>? ?? const [])
                .cast<Map<String, dynamic>>();

            if (parts.isEmpty) {
              return const Center(child: Text('No parts to compare.'));
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        '4-Way Spec Comparison (${parts.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          const DataColumn(label: Text('Spec')),
                          ...parts.map(
                            (p) => DataColumn(
                              label: SizedBox(
                                width: 150,
                                child: Text(
                                  '${p['brand']} ${p['model_name']}',
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                        rows: matrix.map((row) {
                          final attr = row['attribute'] as String? ?? '';
                          final values =
                              row['values'] as Map<String, dynamic>? ?? const {};
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  attr,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              ...parts.map((p) {
                                final pid = p['id'] as String;
                                final val = values[pid];
                                return DataCell(Text('${val ?? '-'}'));
                              }),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
