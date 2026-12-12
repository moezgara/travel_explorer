import 'package:flutter/material.dart';

import '../providers/country_provider.dart';

/// Region chips + sort menu (MS-03).
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.regions,
    required this.selectedRegion,
    required this.onRegionSelected,
    required this.sortOption,
    required this.onSortSelected,
    required this.resultCount,
  });

  final List<String> regions;
  final String selectedRegion;
  final ValueChanged<String> onRegionSelected;
  final SortOption sortOption;
  final ValueChanged<SortOption> onSortSelected;
  final int resultCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: regions.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final region = regions[index];
              return ChoiceChip(
                label: Text(region),
                selected: region == selectedRegion,
                onSelected: (_) => onRegionSelected(region),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Row(
            children: [
              Text('$resultCount countries',
                  style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              PopupMenuButton<SortOption>(
                initialValue: sortOption,
                onSelected: onSortSelected,
                itemBuilder: (context) => [
                  for (final option in SortOption.values)
                    PopupMenuItem(value: option, child: Text(option.label)),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort, size: 20),
                      const SizedBox(width: 6),
                      Text('Sort: ${sortOption.label}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
