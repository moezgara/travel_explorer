import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/travel_info_provider.dart';
import '../utils/formatters.dart';

/// Currency converter (second API: Frankfurter, from currencies[0].code).
class CurrencyConverterCard extends StatefulWidget {
  const CurrencyConverterCard({super.key, required this.country});

  final Country country;

  @override
  State<CurrencyConverterCard> createState() => _CurrencyConverterCardState();
}

class _CurrencyConverterCardState extends State<CurrencyConverterCard> {
  static const List<String> _baseCurrencies = ['EUR', 'USD'];

  // Local UI state: the typed amount and the chosen base currency.
  // The rate itself (API data) lives in TravelInfoProvider.
  final TextEditingController _amountController = TextEditingController(text: '100');
  String _base = 'EUR';

  String? get _target => widget.country.currencyCode;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRate());
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _loadRate({bool force = false}) {
    final target = _target;
    if (!mounted || target == null) return;
    context.read<TravelInfoProvider>().loadRate(_base, target, force: force);
  }

  void _changeBase(String base) {
    setState(() => _base = base);
    _loadRate();
  }

  double get _amount =>
      double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = _target;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Currency converter',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text('Live rates · Frankfurter', style: theme.textTheme.bodySmall),
            const SizedBox(height: 12),
            if (target == null)
              const Text('No currency information for this country.')
            else ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Amount'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SegmentedButton<String>(
                    segments: [
                      for (final c in _baseCurrencies)
                        ButtonSegment(value: c, label: Text(c)),
                    ],
                    selected: {_base},
                    onSelectionChanged: (selection) => _changeBase(selection.first),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ConversionResult(amount: _amount, from: _base, to: target, onRetry: () => _loadRate(force: true)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConversionResult extends StatelessWidget {
  const _ConversionResult({
    required this.amount,
    required this.from,
    required this.to,
    required this.onRetry,
  });

  final double amount;
  final String from;
  final String to;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final info = context.watch<TravelInfoProvider>();
    final theme = Theme.of(context);
    final error = info.rateError(from, to);
    final rate = info.rate(from, to);

    if (info.isRateLoading(from, to)) {
      return const LinearProgressIndicator();
    }
    if (error != null) {
      return Row(
        children: [
          Icon(Icons.info_outline, color: theme.colorScheme.tertiary),
          const SizedBox(width: 8),
          // Clear message instead of a crash (TND, MAD, DZD...).
          Expanded(child: Text(error.message)),
          if (error.isRetryUseful)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      );
    }
    if (rate == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Formatters.money(amount * rate, to),
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text('1 $from = ${rate.toStringAsFixed(4)} $to'),
      ],
    );
  }
}
