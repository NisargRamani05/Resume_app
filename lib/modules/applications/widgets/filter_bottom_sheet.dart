import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/application.dart';
import '../../../providers/search_filter_provider.dart';
import '../../../providers/resume_provider.dart';

class FilterBottomSheet extends ConsumerWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filterState = ref.watch(searchFilterNotifierProvider);
    final filterNotifier = ref.read(searchFilterNotifierProvider.notifier);
    final resumes = ref.watch(resumeNotifierProvider);

    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filter & Sort', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () {
                  filterNotifier.resetFilters();
                  Navigator.pop(context);
                },
                child: const Text('Reset'),
              ),
            ],
          ),
          const Divider(),
          const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: filterState.sortOption,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'Latest Applied', child: Text('Latest Applied')),
              DropdownMenuItem(value: 'Oldest Applied', child: Text('Oldest Applied')),
              DropdownMenuItem(value: 'Company A-Z', child: Text('Company A-Z')),
              DropdownMenuItem(value: 'Status', child: Text('Status')),
            ],
            onChanged: (val) {
              if (val != null) filterNotifier.updateSortOption(val);
            },
          ),
          const SizedBox(height: 16),
          const Text('Status Filter', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            children: ApplicationStatus.values.map((status) {
              final isSelected = filterState.statusFilter == status;
              return ChoiceChip(
                label: Text(status.displayName),
                selected: isSelected,
                onSelected: (selected) {
                  filterNotifier.updateStatusFilter(selected ? status : null);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          const Text('Resume Used', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String?>(
            value: filterState.resumeFilter,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              const DropdownMenuItem(value: null, child: Text('All Resumes')),
              ...resumes.map((r) => DropdownMenuItem(value: r.id, child: Text(r.fullName))),
            ],
            onChanged: (val) {
              filterNotifier.updateResumeFilter(val);
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }
}
