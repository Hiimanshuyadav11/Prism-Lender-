import 'credit_profile.dart';
import 'dashboard.dart';
import 'insights.dart';
import 'loan.dart';

class PersonaBundle {
  PersonaBundle({
    required this.merchantId,
    required this.personaKey,
    required this.dashboard,
    required this.creditProfile,
    required this.insights,
    required this.loanOffer,
  });

  factory PersonaBundle.fromJson(Map<String, dynamic> j) => PersonaBundle(
        merchantId: j['merchant_id'] as String? ?? '',
        personaKey: j['persona_key'] as String? ?? '',
        dashboard: DashboardData.fromJson(Map<String, dynamic>.from(j['dashboard'] as Map? ?? {})),
        creditProfile: CreditProfileData.fromJson(Map<String, dynamic>.from(j['credit_profile'] as Map? ?? {})),
        insights: InsightsData.fromJson(Map<String, dynamic>.from(j['insights'] as Map? ?? {})),
        loanOffer: LoanOffer.fromJson(Map<String, dynamic>.from(j['loan_offer'] as Map? ?? {})),
      );

  final String merchantId;
  final String personaKey;
  final DashboardData dashboard;
  final CreditProfileData creditProfile;
  final InsightsData insights;
  final LoanOffer loanOffer;
}
