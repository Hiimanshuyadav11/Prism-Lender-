class DailyRevenuePoint {
  DailyRevenuePoint({required this.date, required this.revenue});

  factory DailyRevenuePoint.fromJson(Map<String, dynamic> j) => DailyRevenuePoint(
        date: j['date'] as String? ?? '',
        revenue: (j['revenue'] as num?)?.toDouble() ?? 0,
      );

  final String date;
  final double revenue;
}

class InsightsData {
  InsightsData({
    required this.period,
    required this.revenueTotal,
    required this.deltaPct,
    required this.dailySeries,
    required this.returning,
    required this.newCustomers,
    required this.retentionRate,
    required this.morning,
    required this.afternoon,
    required this.evening,
    required this.pinCode,
    required this.percentiles,
  });

  factory InsightsData.fromJson(Map<String, dynamic> j) {
    final rev = Map<String, dynamic>.from(j['revenue'] as Map? ?? {});
    final cust = Map<String, dynamic>.from(j['customers'] as Map? ?? {});
    final td = Map<String, dynamic>.from(cust['time_distribution'] as Map? ?? {});
    final peer = Map<String, dynamic>.from(j['peer_benchmark'] as Map? ?? {});
    final pct = Map<String, dynamic>.from(peer['percentiles'] as Map? ?? {});

    return InsightsData(
      period: j['period'] as String? ?? '30d',
      revenueTotal: (rev['total'] as num?)?.toDouble() ?? 0,
      deltaPct: (rev['delta_vs_previous_pct'] as num?)?.toDouble() ?? 0,
      dailySeries: (rev['daily_series'] as List<dynamic>? ?? [])
          .map((e) => DailyRevenuePoint.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      returning: (cust['returning'] as num?)?.toInt() ?? 0,
      newCustomers: (cust['new'] as num?)?.toInt() ?? 0,
      retentionRate: (cust['retention_rate'] as num?)?.toDouble() ?? 0,
      morning: (td['morning'] as num?)?.toDouble() ?? 0,
      afternoon: (td['afternoon'] as num?)?.toDouble() ?? 0,
      evening: (td['evening'] as num?)?.toDouble() ?? 0,
      pinCode: peer['pin_code'] as String? ?? '',
      percentiles: {
        'revenue': (pct['revenue'] as num?)?.toInt() ?? 0,
        'customers': (pct['customers'] as num?)?.toInt() ?? 0,
        'retention': (pct['retention'] as num?)?.toInt() ?? 0,
        'growth': (pct['growth'] as num?)?.toInt() ?? 0,
      },
    );
  }

  final String period;
  final double revenueTotal;
  final double deltaPct;
  final List<DailyRevenuePoint> dailySeries;
  final int returning;
  final int newCustomers;
  final double retentionRate;
  final double morning;
  final double afternoon;
  final double evening;
  final String pinCode;
  final Map<String, int> percentiles;
}
