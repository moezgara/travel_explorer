import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../utils/formatters.dart';
import 'budget_summary.dart';
import 'flag_image.dart';

/// One planned trip in My Trips.
class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.onEdit,
    required this.onDelete,
  });

  final Trip trip;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 56,
                    height: 38,
                    child: FlagImage(url: trip.flagUrl),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.countryName,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        '${Formatters.date(trip.startDate)} → ${Formatters.date(trip.endDate)}'
                        ' · ${trip.days} ${trip.days == 1 ? 'day' : 'days'}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
              ],
            ),
            if (trip.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(trip.notes),
            ],
            const SizedBox(height: 10),
            BudgetSummary(
              dailyBudget: trip.dailyBudget,
              days: trip.days,
              budgetCurrency: trip.budgetCurrency,
              destinationCurrency: trip.currencyCode,
            ),
          ],
        ),
      ),
    );
  }
}
