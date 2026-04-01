import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/palette.dart';
import '../../core/utils/format_currency.dart';
import '../../data/models/credit_profile.dart';
import '../../providers/app_providers.dart';

class CreditProfileScreen extends ConsumerWidget {
  const CreditProfileScreen({super.key});

  Color _agentColor(String key) {
    switch (key) {
      case 'cf':
        return PrismPalette.agentCashflow;
      case 'cg':
        return PrismPalette.agentCustomer;
      case 'nc':
        return PrismPalette.agentNetwork;
      case 'rs':
        return PrismPalette.agentRisk;
      case 'ti':
        return PrismPalette.agentTax;
      default:
        return PrismPalette.primary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(personaBundleProvider);
    return bundle.when(
      data: (b) {
        final c = b.creditProfile;
        return Scaffold(
          appBar: AppBar(title: const Text('Credit Profile')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('COMPOSITE CREDIT SCORE', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(
                        '${c.riskTier} ${c.compositeScore}',
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text('Pre-Approved: Up to ${formatRupees(c.preApprovedAmount)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 220,
                    child: RadarChart(
                      RadarChartData(
                        dataSets: [
                          RadarDataSet(
                            fillColor: PrismPalette.primary.withValues(alpha: 0.25),
                            borderColor: PrismPalette.primary,
                            entryRadius: 2,
                            dataEntries: c.agentScores
                                .map((a) => RadarEntry(value: (a.score * 100).clamp(0, 100)))
                                .toList(),
                          ),
                        ],
                        radarBackgroundColor: PrismPalette.background,
                        radarBorderData: const BorderSide(color: PrismPalette.disabled),
                        titleTextStyle: Theme.of(context).textTheme.labelSmall,
                        getTitle: (index, angle) {
                          if (index >= c.agentScores.length) {
                            return const RadarChartTitle(text: '');
                          }
                          final short = c.agentScores[index].name.split(' ').first;
                          return RadarChartTitle(text: short, angle: angle);
                        },
                        tickCount: 4,
                        ticksTextStyle: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('AGENT BREAKDOWN', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...c.agentScores.map(
                (a) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: _agentColor(a.colorKey), radius: 8),
                    title: Text(a.name),
                    trailing: Text(a.score.toStringAsFixed(2)),
                    onTap: () => _showAgentSheet(context, a),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💪 STRENGTHS', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...c.strengths.map((s) => Text('• $s')),
                      const SizedBox(height: 12),
                      const Text('📈 AREAS TO IMPROVE', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...c.improvements.map((s) => Text('• $s')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CREDIT IDENTITY BUILDER', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('CIBIL: ${c.cibilScore}'),
                      LinearProgressIndicator(
                        value: (c.cibilScore / 900).clamp(0, 1),
                        minHeight: 8,
                        color: PrismPalette.primary,
                        backgroundColor: PrismPalette.background,
                      ),
                      const SizedBox(height: 12),
                      ...c.journeyStages.map((s) {
                        final done = s['completed'] == true;
                        return ListTile(
                          dense: true,
                          leading: Icon(done ? Icons.check_circle : Icons.radio_button_unchecked, color: done ? PrismPalette.success : PrismPalette.disabled),
                          title: Text(s['label'] as String? ?? '', style: TextStyle(fontWeight: done ? FontWeight.bold : FontWeight.normal)),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
    );
  }

  void _showAgentSheet(BuildContext context, AgentMetric a) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(a.name, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Score: ${a.score.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            const Text('Demo: detailed metrics from backend in production.'),
          ],
        ),
      ),
    );
  }
}
