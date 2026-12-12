import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/travel_info_provider.dart';
import '../utils/formatters.dart';

/// PERSONAL TWIST: Trip budget.
/// Shows the daily budget x number of days, converted into the
/// destination's currency with Frankfurter.
/// Used in the trip form (live preview) and on each trip card.
class BudgetSummary extends StatefulWidget {
  const BudgetSummary({
    super.key,
    required this.dailyBudget,
    required this.days,
    required this.budgetCurrency,
    required this.destinationCurrency,
  });

  final double dailyBudget;
  final int days;
  final String budgetCurrency; // EUR or USD
  final String? destinationCurrency; // e.g. JPY, may be null

  @override
  State<BudgetSummary> createState() => _BudgetSummaryState();
}

class _BudgetSummaryState extends State<BudgetSummary> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRate());
  }

  /// In the form, the user can change the currency or the destination:
  /// then we need the new rate.
  @override
  void didUpdateWidget(BudgetSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.budgetCurrency != widget.budgetCurrency ||
        oldWidget.destinationCurrency != widget.destinationCurrency) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadRate());
    }
  }

  void _loadRate({bool force = false}) {
    final to = widget.destinationCurrency;
    if (!mounted || to == null) return;
    context.read<TravelInfoProvider>().loadRate(widget.budgetCurrency, to, force: force);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = context.watch<TravelInfoProvider>();
    final from = widget.budgetCurrency;
    final to = widget.destinationCurrency;
    final total = widget.dailyBudget * widget.days;

    if (widget.dailyBudget <= 0) {
      return Text('No budget set', style: theme.textTheme.bodySmall);
    }

    final lines = <Widget>[
      Text(
        '${Formatters.money(widget.dailyBudget, from)} / day × ${widget.days} days'
        ' = ${Formatters.money(total, from)}',
      ),
    ];

    if (to == null) {
      lines.add(const Text('Unknown local currency.'));
    } else if (to != from) {
      final error = info.rateError(from, to);
      final converted = info.convert(total, from, to);
      final daily = info.convert(widget.dailyBudget, from, to);

      if (info.isRateLoading(from, to)) {
        lines.add(const Padding(
          padding: EdgeInsets.only(top: 6),
          child: LinearProgressIndicator(),
        ));
      } else if (error != null) {
        lines.add(Row(
          children: [
            Expanded(
              child: Text(
                '${error.message} Budget shown in $from only.',
                style: TextStyle(color: theme.colorScheme.tertiary),
              ),
            ),
            if (error.isRetryUseful)
              TextButton(onPressed: () => _loadRate(force: true), child: const Text('Retry')),
          ],
        ));
      } else if (converted != null && daily != null) {
        lines.add(Text(
          '≈ ${Formatters.money(converted, to)}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ));
        lines.add(Text('${Formatters.money(daily, to)} per day',
            style: theme.textTheme.bodySmall));
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text('Trip budget', style: theme.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 6),
          ...lines,
        ],
      ),
    );
  }
}
