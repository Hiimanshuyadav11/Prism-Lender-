import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/palette.dart';
import '../../core/utils/format_currency.dart';
import '../../providers/app_providers.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(personaBundleProvider);
    return bundle.when(
      data: (b) {
        final ins = b.insights;
        final spots = <FlSpot>[];
        for (var i = 0; i < ins.dailySeries.length; i++) {
          spots.add(FlSpot(i.toDouble(), ins.dailySeries[i].revenue));
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Business Insights')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                children: ['Week', 'Month', '90D', '180D']
                    .map(
                      (l) => ChoiceChip(
                        label: Text(l),
                        selected: l == 'Month',
                        onSelected: (_) {},
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('REVENUE TREND', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('${formatRupees(ins.revenueTotal)} this month'),
                      Text(
                        '${ins.deltaPct >= 0 ? '▲' : '▼'} ${ins.deltaPct.abs().toStringAsFixed(1)}% vs last month',
                        style: TextStyle(color: ins.deltaPct >= 0 ? PrismPalette.success : PrismPalette.error),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: true),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (v, m) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10)),
                                ),
                              ),
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 36,
                                  getTitlesWidget: (v, m) => Text('${(v / 1000).toStringAsFixed(0)}k', style: const TextStyle(fontSize: 10)),
                                ),
                              ),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: spots,
                                isCurved: true,
                                color: PrismPalette.primary,
                                barWidth: 3,
                                dotData: const FlDotData(show: true),
                              ),
                            ],
                          ),
                        ),
                      ),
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
                      const Text('CUSTOMER HEALTH', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Returning: ${ins.returning} (${(ins.retentionRate * 100).toStringAsFixed(0)}%)'),
                      Text('New: ${ins.newCustomers}'),
                      const SizedBox(height: 12),
                      const Text('Top Spend Times:'),
                      Text('🌅 Morning: ${(ins.morning * 100).toStringAsFixed(0)}%'),
                      Text('☀ Afternoon: ${(ins.afternoon * 100).toStringAsFixed(0)}%'),
                      Text('🌙 Evening: ${(ins.evening * 100).toStringAsFixed(0)}%'),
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
                      const Text('PEER COMPARISON', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('PIN: ${ins.pinCode}'),
                      const SizedBox(height: 8),
                      ...ins.percentiles.entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              SizedBox(width: 90, child: Text(e.key)),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: (e.value / 100).clamp(0, 1),
                                  minHeight: 10,
                                  backgroundColor: PrismPalette.background,
                                  color: PrismPalette.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('${e.value}th'),
                            ],
                          ),
                        ),
                      ),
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
}
