import 'package:flutter/material.dart';

import '../../core/constants/palette.dart';

class ConsentManagementScreen extends StatelessWidget {
  const ConsentManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Consent')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('YOUR DATA PERMISSIONS', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('📊 Transaction Analysis'),
                    subtitle: const Text('Granted: 15 Mar 2026\nPurpose: Credit profile building'),
                    value: true,
                    onChanged: (_) {},
                  ),
                  TextButton(onPressed: () => _confirmRevoke(context), child: const Text('Revoke')),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('📋 GST Data (via AA)'),
                    subtitle: const Text('AA Provider: Setu'),
                    value: true,
                    onChanged: (_) {},
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('🔔 Notifications'),
                    value: true,
                    onChanged: (_) {},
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
                  const Text('DATA USAGE LOG', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('15 Mar, 10:35 — Credit profile generated', style: Theme.of(context).textTheme.bodySmall),
                  Text('15 Mar, 10:32 — GST data pulled', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {},
            child: const Text('Delete All My Data', style: TextStyle(color: PrismPalette.error)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRevoke(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Revoke?'),
        content: const Text('Are you sure? This may affect your credit assessment.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Revoke')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo: revocation logged')));
    }
  }
}
