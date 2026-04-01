import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/palette.dart';
import '../../core/utils/format_currency.dart';
import '../../data/models/dashboard.dart';
import '../../providers/app_providers.dart';
import '../consent/consent_management_screen.dart';
import '../credit/credit_profile_screen.dart';
import '../insights/insights_screen.dart';
import '../loans/loan_journey_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/floating_mic_button.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onSwitchTab});

  final void Function(int tabIndex) onSwitchTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(personaBundleProvider);
    return bundle.when(
      data: (data) => _HomeBody(
        onSwitchTab: onSwitchTab,
        merchantName: data.dashboard.merchant.name,
        businessName: data.dashboard.merchant.businessName,
        today: data.dashboard.today,
        alerts: data.dashboard.alerts,
      ),
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({
    required this.onSwitchTab,
    required this.merchantName,
    required this.businessName,
    required this.today,
    required this.alerts,
  });

  final void Function(int tabIndex) onSwitchTab;
  final String merchantName;
  final String businessName;
  final TodayStats today;
  final List<DashboardAlert> alerts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider).value ?? true;
    final hour = DateTime.now().hour;
    String greet;
    if (hour < 12) {
      greet = 'Good Morning';
    } else if (hour < 17) {
      greet = 'Namaste';
    } else {
      greet = 'Shubh Sandhya';
    }

    return Scaffold(
      drawer: _PrismDrawer(
        onSettings: () {
          Navigator.pop(context);
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
        },
        onConsent: () {
          Navigator.pop(context);
          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ConsentManagementScreen()));
        },
      ),
      floatingActionButton: FloatingMicButton(
        onTap: () => onSwitchTab(1),
        onLongPress: () {
          showModalBottomSheet<void>(
            context: context,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.today),
                    title: const Text('Aaj kitna hua?'),
                    onTap: () {
                      Navigator.pop(ctx);
                      onSwitchTab(1);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.account_balance),
                    title: const Text('Loan chahiye'),
                    onTap: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LoanJourneyScreen()));
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              leading: Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
              title: const Text('PRISM LENDER'),
              actions: [
                IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text('$greet, $merchantName ji', style: Theme.of(context).textTheme.titleLarge),
                  Text(businessName, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.circle, size: 12, color: online ? PrismPalette.success : PrismPalette.warning),
                      const SizedBox(width: 6),
                      Text(online ? 'Online | Soundbox Connected' : 'Offline Mode | Soundbox Simulated'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InsightsScreen())),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("TODAY'S COLLECTION", style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 8),
                            Text(
                              formatRupees(today.totalRevenue),
                              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: PrismPalette.secondary,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  today.deltaVsYesterdayPct >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                                  size: 18,
                                  color: today.deltaVsYesterdayPct >= 0 ? PrismPalette.success : PrismPalette.error,
                                ),
                                Text(
                                  '${today.deltaVsYesterdayPct.abs().toStringAsFixed(1)}% vs yesterday',
                                  style: TextStyle(
                                    color: today.deltaVsYesterdayPct >= 0 ? PrismPalette.success : PrismPalette.error,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text('${today.transactionCount} transactions | ${today.uniqueCustomers} customers'),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (today.progressPct / 100).clamp(0, 1),
                                minHeight: 8,
                                backgroundColor: PrismPalette.background,
                                color: PrismPalette.primary,
                              ),
                            ),
                            Text(
                              '(vs daily average ${formatRupees(today.dailyAverage)})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('⚡ SMART ALERTS', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 140,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: alerts.length.clamp(0, 3),
                      separatorBuilder: (context, index) => const SizedBox(width: 12),
                      itemBuilder: (ctx, i) {
                        final a = alerts[i];
                        final priority = a.priority;
                        Color c = PrismPalette.warning;
                        if (priority == 'high') c = PrismPalette.error;
                        if (priority == 'low') c = PrismPalette.success;
                        return SizedBox(
                          width: 280,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.circle, size: 10, color: c),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(a.titleHi, maxLines: 2, overflow: TextOverflow.ellipsis)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(a.bodyHi, maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: () {},
                                    child: Text(a.cta == 'loan_detail' ? 'Detail →' : 'Sunein →'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _quickPill(context, Icons.bar_chart, 'Aaj', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InsightsScreen()))),
                        _quickPill(context, Icons.account_balance, 'Loan', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LoanJourneyScreen()))),
                        _quickPill(context, Icons.people, 'Cust', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InsightsScreen()))),
                        _quickPill(context, Icons.trending_up, 'Fore', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InsightsScreen()))),
                        _quickPill(context, Icons.verified, 'Cred', () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CreditProfileScreen()))),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickPill(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 20, color: PrismPalette.primary),
        label: Text(label),
        onPressed: onTap,
      ),
    );
  }
}

class _PrismDrawer extends StatelessWidget {
  const _PrismDrawer({required this.onSettings, required this.onConsent});

  final VoidCallback onSettings;
  final VoidCallback onConsent;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: PrismPalette.primary),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text('PRISM LENDER', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ),
          ),
          ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: onSettings),
          ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: const Text('Consent & Privacy'), onTap: onConsent),
          ListTile(leading: const Icon(Icons.help_outline), title: const Text('Help'), onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}
