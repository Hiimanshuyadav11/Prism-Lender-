import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/palette.dart';
import '../../core/utils/format_currency.dart';
import '../../providers/app_providers.dart';

class LoanJourneyScreen extends ConsumerStatefulWidget {
  const LoanJourneyScreen({super.key});

  @override
  ConsumerState<LoanJourneyScreen> createState() => _LoanJourneyScreenState();
}

class _LoanJourneyScreenState extends ConsumerState<LoanJourneyScreen> {
  int _step = 0;
  double _amount = 200000;
  int _kfsSecondsLeft = 10;
  bool _kfsDone = false;
  bool _gst = true;
  bool _txn = true;
  bool _share = true;
  final List<bool> _confirmChecks = [true, true, true];

  void _tickKfs() {
    Future<void>.delayed(const Duration(seconds: 1), () {
      if (!mounted || _step != 1) return;
      setState(() {
        if (_kfsSecondsLeft > 0) {
          _kfsSecondsLeft--;
          _tickKfs();
        } else {
          _kfsDone = true;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bundle = ref.watch(personaBundleProvider);
    return bundle.when(
      data: (b) {
        final offer = b.loanOffer;
        if (_amount > offer.amount) _amount = offer.amount.toDouble();
        final rate = offer.interestPa / 100 / 12;
        final n = offer.tenureMonths;
        final emi = (_amount * rate * math.pow(1 + rate, n)) / (math.pow(1 + rate, n) - 1);

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text('Loan Application — Step ${_step + 1} of 5'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) => _stepIndicator(i, _step >= i)),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: _buildStepContent(offer, emi),
                ),
                const SizedBox(height: 16),
                _buildStepControls(),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
    );
  }

  Widget _stepIndicator(int index, bool active) {
    return Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? PrismPalette.primary : PrismPalette.surface,
        border: Border.all(color: active ? PrismPalette.primary : PrismPalette.secondary.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Text(
          '${index + 1}',
          style: TextStyle(
            color: active ? Colors.white : PrismPalette.secondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(dynamic offer, double emi) {
    switch (_step) {
      case 0:
        return _stepOffer(offer.amount.toDouble(), emi);
      case 1:
        return _stepKfs(offer, emi);
      case 2:
        return _stepConsent();
      case 3:
        return _stepConfirm(emi, offer.tenureMonths);
      case 4:
        return _stepStatus();
      default:
        return const SizedBox();
    }
  }

  Widget _buildStepControls() {
    final canContinue = _step != 1 || _kfsDone;
    final canSubmit = _step == 3 && _confirmChecks.every((e) => e);

    return Row(
      children: [
        if (_step > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => _step--),
              child: const Text('← Back'),
            ),
          ),
        if (_step > 0 && _step < 4) const SizedBox(width: 12),
        if (_step < 4)
          Expanded(
            child: FilledButton(
              onPressed: canContinue
                  ? () {
                      setState(() {
                        _step++;
                        if (_step == 1) {
                          _kfsSecondsLeft = 10;
                          _kfsDone = false;
                          _tickKfs();
                        }
                      });
                    }
                  : null,
              child: Text(_step == 1 && !canContinue ? 'Please Read...' : 'Continue →'),
            ),
          ),
        if (_step == 3)
          Expanded(
            child: FilledButton(
              onPressed: canSubmit ? () => setState(() => _step = 4) : null,
              child: const Text('Submit ✓'),
            ),
          ),
      ],
    );
  }

  Widget _statusStep(String label, bool completed) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: completed ? PrismPalette.success : PrismPalette.surface,
            border: Border.all(color: completed ? PrismPalette.success : PrismPalette.secondary.withValues(alpha: 0.3)),
          ),
          child: completed ? const Icon(Icons.check, color: Colors.white, size: 20) : const Icon(Icons.circle, color: PrismPalette.secondary),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _stepOffer(double maxAmount, double emi) {
    final bundle = ref.watch(personaBundleProvider).value!;
    final today = bundle.dashboard.today;
    final avgRevenue = today.totalRevenue / 30; // approx daily
    final maxEmi = (avgRevenue * 0.3).round(); // 30% of avg revenue
    final emiPercent = (emi / avgRevenue * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('YOUR LOAN OFFER', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Amount: ${formatRupees(_amount.round())}'),
                Text('Interest: 14.5% p.a.'),
                Text('Tenure: 12 months'),
                Text('Monthly EMI: ${formatRupees(emi.round())}'),
                Text('Processing: ${formatRupees(2000)} (1%)'),
                Text('Total Cost: ${formatRupees((_amount + 2000 + (_amount * 0.145)).round())}'),
                const SizedBox(height: 8),
                const Text('Lender: XYZ Bank Ltd.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Modify Amount', style: TextStyle(fontWeight: FontWeight.bold)),
        Slider(
          value: _amount.clamp(10000, maxAmount),
          min: 10000,
          max: maxAmount,
          divisions: 20,
          label: formatRupees(_amount.round()),
          onChanged: (v) => setState(() => _amount = v),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('EMI AFFORDABILITY', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Your avg monthly revenue: ${formatRupees((avgRevenue * 30).round())}'),
                Text('Recommended max EMI: ${formatRupees(maxEmi)} (30%)'),
                Text('This EMI: ${formatRupees(emi.round())} ($emiPercent%)'),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: emi / (avgRevenue * 30),
                  backgroundColor: PrismPalette.surface,
                  valueColor: AlwaysStoppedAnimation(emiPercent <= 30 ? PrismPalette.success : PrismPalette.warning),
                ),
                Text(
                  emiPercent <= 30 ? '✅ Within recommended range' : '⚠️ Above recommended',
                  style: TextStyle(color: emiPercent <= 30 ? PrismPalette.success : PrismPalette.warning),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                child: const Text('Modify Amount ↕'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () {},
                child: const Text('Continue →'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stepKfs(dynamic offer, double emi) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('KEY FACT STATEMENT', style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('(RBI Mandated Disclosure)', style: TextStyle(fontSize: 12)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Loan Amount: ${formatRupees(_amount.round())}'),
                Text('Annual Rate (APR): ${offer.interestPa}%'),
                Text('Tenure: ${offer.tenureMonths} months'),
                Text('Monthly EMI: ${formatRupees(emi.round())}'),
                Text('Total Interest: ${formatRupees((_amount * offer.interestPa / 100).round())}'),
                Text('Processing Fee: ${formatRupees(2000)}'),
                Text('GST on Fees: ${formatRupees(360)}'),
                Text('Insurance (opt): ${formatRupees(0)}'),
                Text('Other Charges: ${formatRupees(0)}'),
                const Divider(),
                Text('Total Cost of Credit: ${formatRupees((_amount + 2000 + 360 + (_amount * offer.interestPa / 100)).round())}'),
                const SizedBox(height: 8),
                const Text('Prepayment: Allowed after 3 EMIs'),
                const Text('Penalty: None'),
                const Text('Cooling-Off: 1 day after acceptance to cancel'),
                const SizedBox(height: 8),
                const Text('Lender: XYZ Bank Ltd.'),
                const Text('NBFC Reg: RBI/2024/xxx'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.volume_up),
          label: const Text('Sunein — Listen in Hindi'),
        ),
        const SizedBox(height: 16),
        if (!_kfsDone)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PrismPalette.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer, color: PrismPalette.warning),
                const SizedBox(width: 8),
                Text('Please read for $_kfsSecondsLeft more seconds...'),
              ],
            ),
          ),
        if (_kfsDone)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PrismPalette.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: PrismPalette.success),
                SizedBox(width: 8),
                Text('You may continue'),
              ],
            ),
          ),
      ],
    );
  }

  Widget _stepConsent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('DATA CONSENT', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Loan process ke liye hum yeh data access karenge:'),
        const SizedBox(height: 16),
        Card(
          child: CheckboxListTile(
            value: _txn,
            onChanged: (v) => setState(() => _txn = v ?? true),
            title: const Text('☑ Soundbox transaction history'),
            subtitle: const Text('Purpose: Revenue analysis\nLast 180 days'),
          ),
        ),
        Card(
          child: CheckboxListTile(
            value: _gst,
            onChanged: (v) => setState(() => _gst = v ?? true),
            title: const Text('☑ GST Data (via AA)'),
            subtitle: const Text('Purpose: Income verification\n[Optional — skip if no GST]'),
          ),
        ),
        Card(
          child: CheckboxListTile(
            value: _share,
            onChanged: (v) => setState(() => _share = v ?? true),
            title: const Text('☑ Share credit profile with XYZ Bank Ltd.'),
            subtitle: const Text('Purpose: For this loan'),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Each consent can be revoked anytime from Settings → Privacy'),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AA REDIRECT', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('(Opens Setu AA / Sahamati flow)'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {},
                  child: const Text('Open Account Aggregator →'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepConfirm(double emi, int tenureMonths) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('FINAL CONFIRMATION', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Amount: ${formatRupees(_amount.round())}'),
                Text('EMI: ${formatRupees(emi.round())} × $tenureMonths months'),
                Text('First EMI: ${DateTime.now().add(const Duration(days: 15)).toString().split(' ')[0]}'),
                const Text('Lender: XYZ Bank Ltd.'),
                const SizedBox(height: 12),
                CheckboxListTile(
                  value: _confirmChecks[0],
                  onChanged: (v) => setState(() => _confirmChecks[0] = v ?? false),
                  title: const Text('✅ I have read the KFS'),
                ),
                CheckboxListTile(
                  value: _confirmChecks[1],
                  onChanged: (v) => setState(() => _confirmChecks[1] = v ?? false),
                  title: const Text('✅ I consent to data sharing'),
                ),
                CheckboxListTile(
                  value: _confirmChecks[2],
                  onChanged: (v) => setState(() => _confirmChecks[2] = v ?? false),
                  title: const Text('✅ I understand the cooling-off period of 1 day'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('🎤 Bolein "Haan" to confirm'),
        const SizedBox(height: 8),
        const Text('OR'),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _confirmChecks.every((e) => e) ? () => setState(() => _step = 4) : null,
          child: const Text('Submit Application ✓'),
        ),
        const SizedBox(height: 8),
        const Text('(You can cancel within 1 day)', style: TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _stepStatus() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('APPLICATION STATUS', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statusStep('Submit', true),
                    _statusStep('Review', true),
                    _statusStep('Approve', false),
                    _statusStep('Disburse', false),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Current: Under Lender Review'),
                const Text('Expected: 2-4 hours'),
                const SizedBox(height: 8),
                Text('Cooling-off period active until ${DateTime.now().add(const Duration(days: 1)).toString().split(' ')[0]}, 3:00 PM'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                child: const Text('Cancel Application'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('🏠 Go Home'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text('🎤 Ask Status', textAlign: TextAlign.center),
      ],
    );
  }
}
