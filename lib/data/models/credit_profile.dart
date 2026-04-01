class AgentMetric {
  AgentMetric({required this.name, required this.score, required this.colorKey});

  final String name;
  final double score;
  final String colorKey;
}

class CreditProfileData {
  CreditProfileData({
    required this.compositeScore,
    required this.riskTier,
    required this.preApprovedAmount,
    required this.agentScores,
    required this.strengths,
    required this.improvements,
    required this.cibilScore,
    required this.journeyStages,
    required this.journeyStage,
  });

  factory CreditProfileData.fromJson(Map<String, dynamic> j) {
    final agents = Map<String, dynamic>.from(j['agents'] as Map? ?? {});
    final keys = ['cashflow_oracle', 'customer_genome', 'network_cartographer', 'risk_sentinel', 'tax_intelligence'];
    final labels = ['Cashflow Oracle', 'Customer Genome', 'Network Cartographer', 'Risk Sentinel', 'Tax Intelligence'];
    final colors = ['cf', 'cg', 'nc', 'rs', 'ti'];
    final agentScores = <AgentMetric>[];
    for (var i = 0; i < keys.length; i++) {
      final a = agents[keys[i]];
      if (a is Map) {
        final m = Map<String, dynamic>.from(a);
        final score = (m['score'] as num?)?.toDouble() ?? 0;
        agentScores.add(AgentMetric(name: labels[i], score: score, colorKey: colors[i]));
      }
    }
    final exp = Map<String, dynamic>.from(j['explainability'] as Map? ?? {});
    final strengths = (exp['strengths'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    final improvements = (exp['improvements'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    final ci = Map<String, dynamic>.from(j['credit_identity'] as Map? ?? {});
    final stages = (ci['journey_stages'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return CreditProfileData(
      compositeScore: (j['composite_score'] as num?)?.toInt() ?? 0,
      riskTier: j['risk_tier'] as String? ?? '',
      preApprovedAmount: (j['pre_approved_amount'] as num?)?.toInt() ?? 0,
      agentScores: agentScores,
      strengths: strengths,
      improvements: improvements,
      cibilScore: (ci['cibil_score'] as num?)?.toInt() ?? 0,
      journeyStages: stages,
      journeyStage: (ci['journey_stage'] as num?)?.toInt() ?? 0,
    );
  }

  final int compositeScore;
  final String riskTier;
  final int preApprovedAmount;
  final List<AgentMetric> agentScores;
  final List<String> strengths;
  final List<String> improvements;
  final int cibilScore;
  final List<Map<String, dynamic>> journeyStages;
  final int journeyStage;
}
