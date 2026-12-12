/// A trip planned by the user, saved with shared_preferences.
///
/// We keep a copy of the country name, flag and currency so that
/// My Trips can be shown even before the country list is loaded.
class Trip {
  final String id;
  final String countryCode;
  final String countryName;
  final String flagUrl;
  final String? currencyCode; // destination currency, e.g. "JPY"
  final DateTime startDate;
  final DateTime endDate;
  final String notes;
  final double dailyBudget; // personal twist: budget per day
  final String budgetCurrency; // currency of the budget: "EUR" or "USD"

  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.flagUrl,
    required this.startDate,
    required this.endDate,
    this.currencyCode,
    this.notes = '',
    this.dailyBudget = 0,
    this.budgetCurrency = 'EUR',
  });

  /// Number of days, first and last day included.
  /// We compare UTC dates so a daylight-saving change (23h day)
  /// cannot remove one day.
  int get days => countDays(startDate, endDate);

  /// Static so the trip form can show the number of days
  /// before the Trip object exists.
  static int countDays(DateTime from, DateTime to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays + 1;
  }

  double get totalBudget => dailyBudget * days;

  bool get hasBudget => dailyBudget > 0;

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        countryCode: json['countryCode'] as String,
        countryName: json['countryName'] as String,
        flagUrl: json['flagUrl'] as String? ?? '',
        currencyCode: json['currencyCode'] as String?,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        notes: json['notes'] as String? ?? '',
        dailyBudget: (json['dailyBudget'] as num?)?.toDouble() ?? 0,
        budgetCurrency: json['budgetCurrency'] as String? ?? 'EUR',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'countryName': countryName,
        'flagUrl': flagUrl,
        'currencyCode': currencyCode,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'notes': notes,
        'dailyBudget': dailyBudget,
        'budgetCurrency': budgetCurrency,
      };
}
