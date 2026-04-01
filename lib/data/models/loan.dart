class LoanOffer {
  LoanOffer({
    required this.amount,
    required this.interestPa,
    required this.tenureMonths,
    required this.emi,
    required this.processingFee,
    required this.totalCost,
    required this.lenderName,
    required this.riskTier,
  });

  factory LoanOffer.fromJson(Map<String, dynamic> j) => LoanOffer(
        amount: (j['amount'] as num?)?.toInt() ?? 0,
        interestPa: (j['interest_pa'] as num?)?.toDouble() ?? 0,
        tenureMonths: (j['tenure_months'] as num?)?.toInt() ?? 12,
        emi: (j['emi'] as num?)?.toInt() ?? 0,
        processingFee: (j['processing_fee'] as num?)?.toInt() ?? 0,
        totalCost: (j['total_cost'] as num?)?.toInt() ?? 0,
        lenderName: j['lender_name'] as String? ?? '',
        riskTier: j['risk_tier'] as String? ?? '',
      );

  final int amount;
  final double interestPa;
  final int tenureMonths;
  final int emi;
  final int processingFee;
  final int totalCost;
  final String lenderName;
  final String riskTier;
}
