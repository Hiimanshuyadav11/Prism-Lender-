class MerchantInfo {
  MerchantInfo({
    required this.name,
    required this.businessName,
    required this.businessType,
    required this.merchantId,
  });

  factory MerchantInfo.fromJson(Map<String, dynamic> j) => MerchantInfo(
        name: j['name'] as String? ?? '',
        businessName: j['business_name'] as String? ?? '',
        businessType: j['business_type'] as String? ?? '',
        merchantId: j['merchant_id'] as String? ?? '',
      );

  final String name;
  final String businessName;
  final String businessType;
  final String merchantId;
}

class TodayStats {
  TodayStats({
    required this.totalRevenue,
    required this.transactionCount,
    required this.uniqueCustomers,
    required this.deltaVsYesterdayPct,
    required this.dailyAverage,
    required this.progressPct,
    this.lastTransactionTime,
  });

  factory TodayStats.fromJson(Map<String, dynamic> j) => TodayStats(
        totalRevenue: (j['total_revenue'] as num?)?.toInt() ?? 0,
        transactionCount: (j['transaction_count'] as num?)?.toInt() ?? 0,
        uniqueCustomers: (j['unique_customers'] as num?)?.toInt() ?? 0,
        deltaVsYesterdayPct: (j['delta_vs_yesterday_pct'] as num?)?.toDouble() ?? 0,
        dailyAverage: (j['daily_average'] as num?)?.toInt() ?? 0,
        progressPct: (j['progress_pct'] as num?)?.toDouble() ?? 0,
        lastTransactionTime: j['last_transaction_time'] as String?,
      );

  final int totalRevenue;
  final int transactionCount;
  final int uniqueCustomers;
  final double deltaVsYesterdayPct;
  final int dailyAverage;
  final double progressPct;
  final String? lastTransactionTime;
}

class DashboardAlert {
  DashboardAlert({
    required this.id,
    required this.type,
    required this.priority,
    required this.titleHi,
    required this.bodyHi,
    required this.cta,
    required this.read,
  });

  factory DashboardAlert.fromJson(Map<String, dynamic> j) => DashboardAlert(
        id: j['id'] as String? ?? '',
        type: j['type'] as String? ?? '',
        priority: j['priority'] as String? ?? 'medium',
        titleHi: j['title_hi'] as String? ?? '',
        bodyHi: j['body_hi'] as String? ?? '',
        cta: j['cta'] as String? ?? '',
        read: j['read'] as bool? ?? false,
      );

  final String id;
  final String type;
  final String priority;
  final String titleHi;
  final String bodyHi;
  final String cta;
  final bool read;
}

class CreditSummary {
  CreditSummary({
    required this.score,
    required this.tier,
    required this.activeLoans,
    required this.preApprovedAmount,
  });

  factory CreditSummary.fromJson(Map<String, dynamic> j) => CreditSummary(
        score: (j['score'] as num?)?.toInt() ?? 0,
        tier: j['tier'] as String? ?? '',
        activeLoans: (j['active_loans'] as num?)?.toInt() ?? 0,
        preApprovedAmount: (j['pre_approved_amount'] as num?)?.toInt() ?? 0,
      );

  final int score;
  final String tier;
  final int activeLoans;
  final int preApprovedAmount;
}

class DashboardData {
  DashboardData({
    required this.merchant,
    required this.today,
    required this.alerts,
    required this.creditSummary,
  });

  factory DashboardData.fromJson(Map<String, dynamic> j) => DashboardData(
        merchant: MerchantInfo.fromJson(Map<String, dynamic>.from(j['merchant'] as Map? ?? {})),
        today: TodayStats.fromJson(Map<String, dynamic>.from(j['today'] as Map? ?? {})),
        alerts: (j['alerts'] as List<dynamic>? ?? [])
            .map((e) => DashboardAlert.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        creditSummary: CreditSummary.fromJson(Map<String, dynamic>.from(j['credit_summary'] as Map? ?? {})),
      );

  final MerchantInfo merchant;
  final TodayStats today;
  final List<DashboardAlert> alerts;
  final CreditSummary creditSummary;
}
