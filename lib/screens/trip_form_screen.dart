import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/country_provider.dart';
import '../providers/trip_provider.dart';
import '../utils/formatters.dart';
import '../widgets/budget_summary.dart';

/// Create or edit a trip: destination, dates, notes, daily budget.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip, this.initialCountry});

  /// Not null = edit mode.
  final Trip? trip;

  /// Not null = opened from a country's detail screen.
  final Country? initialCountry;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  static const List<String> _budgetCurrencies = ['EUR', 'USD'];

  Country? _country;
  DateTimeRange? _dates;
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  String _budgetCurrency = 'EUR';

  bool get _isEditing => widget.trip != null;

  /// The destination can be chosen only for a brand new trip.
  bool get _canChooseDestination => widget.trip == null && widget.initialCountry == null;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    if (trip != null) {
      // context.read is allowed in initState (watch is not).
      _country = context.read<CountryProvider>().countryByCode(trip.countryCode);
      _dates = DateTimeRange(start: trip.startDate, end: trip.endDate);
      _notesController.text = trip.notes;
      _budgetController.text = trip.hasBudget ? trip.dailyBudget.toStringAsFixed(0) : '';
      _budgetCurrency = trip.budgetCurrency;
    } else {
      _country = widget.initialCountry;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  double get _dailyBudget =>
      double.tryParse(_budgetController.text.replaceAll(',', '.')) ?? 0;

  String? get _destinationName => _country?.name ?? widget.trip?.countryName;
  String? get _destinationCurrency => _country?.currencyCode ?? widget.trip?.currencyCode;

  Future<void> _pickDates() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _dates;
    // When editing an old trip, its start date must stay selectable.
    final firstDate =
        current != null && current.start.isBefore(today) ? current.start : today;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: today.add(const Duration(days: 730)),
      initialDateRange: current,
      helpText: 'Trip dates',
    );
    if (picked != null) setState(() => _dates = picked);
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    final dates = _dates;
    final code = _country?.code ?? widget.trip?.countryCode;

    if (code == null) {
      messenger.showSnackBar(const SnackBar(content: Text('Choose a destination.')));
      return;
    }
    if (dates == null) {
      messenger.showSnackBar(const SnackBar(content: Text('Choose the trip dates.')));
      return;
    }

    final trip = Trip(
      id: widget.trip?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      countryCode: code,
      countryName: _destinationName ?? code,
      flagUrl: _country?.flagUrl ?? widget.trip?.flagUrl ?? '',
      currencyCode: _destinationCurrency,
      startDate: dates.start,
      endDate: dates.end,
      notes: _notesController.text.trim(),
      dailyBudget: _dailyBudget,
      budgetCurrency: _budgetCurrency,
    );

    context.read<TripProvider>().saveTrip(trip);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text('Trip to ${trip.countryName} saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dates = _dates;
    final days = dates == null ? 0 : Trip.countDays(dates.start, dates.end);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit trip' : 'New trip')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Destination', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          if (_canChooseDestination)
            _DestinationPicker(
              selected: _country,
              onSelected: (country) => setState(() => _country = country),
            )
          else
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place),
              title: Text(_destinationName ?? '-'),
            ),
          const SizedBox(height: 20),
          Text('Dates', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickDates,
            icon: const Icon(Icons.date_range),
            label: Text(dates == null
                ? 'Choose dates'
                : '${Formatters.date(dates.start)} → ${Formatters.date(dates.end)} ($days days)'),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes',
              hintText: 'Places to visit, hotel, ideas...',
            ),
          ),
          const SizedBox(height: 20),
          Text('Daily budget (personal twist)', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _budgetController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Per day', hintText: '50'),
                  // setState: the BudgetSummary preview below is rebuilt.
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              SegmentedButton<String>(
                segments: [
                  for (final c in _budgetCurrencies) ButtonSegment(value: c, label: Text(c)),
                ],
                selected: {_budgetCurrency},
                onSelectionChanged: (s) => setState(() => _budgetCurrency = s.first),
              ),
            ],
          ),
          if (days > 0 && _dailyBudget > 0) ...[
            const SizedBox(height: 12),
            BudgetSummary(
              dailyBudget: _dailyBudget,
              days: days,
              budgetCurrency: _budgetCurrency,
              destinationCurrency: _destinationCurrency,
            ),
          ],
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(_isEditing ? 'Save changes' : 'Save trip'),
          ),
        ],
      ),
    );
  }
}

/// Searchable dropdown of all countries.
class _DestinationPicker extends StatelessWidget {
  const _DestinationPicker({required this.selected, required this.onSelected});

  final Country? selected;
  final ValueChanged<Country?> onSelected;

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountryProvider>().allCountriesByName;
    if (countries.isEmpty) {
      return const Text('The country list is not loaded. Go back to Explore and retry.');
    }
    return DropdownMenu<Country>(
      expandedInsets: EdgeInsets.zero, // full width
      initialSelection: selected,
      enableFilter: true, // typing filters the list
      requestFocusOnTap: true,
      menuHeight: 320,
      hintText: 'Type a country',
      onSelected: onSelected,
      dropdownMenuEntries: [
        for (final country in countries)
          DropdownMenuEntry(value: country, label: country.name),
      ],
    );
  }
}
