import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../providers/app_providers.dart';
import '../consent/consent_management_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const ListTile(title: Text('LANGUAGE'), subtitle: Text('हिंदी (Hindi)')),
          const Divider(),
          const ListTile(
            title: Text('VOICE'),
            subtitle: Text('Speed: Normal • Auto-Listen: ON\n(Demo: connect backend TTS/ASR)'),
          ),
          const Divider(),
          ListTile(
            title: const Text('DEVICE & CONNECTIVITY'),
            subtitle: Text(
              'Mode: ${AppConfig.instance.mode.name}\n'
              'SLM: ${AppConfig.instance.enableSlm ? "enabled" : "disabled (demo)"}\n'
              'Last sync: demo',
            ),
          ),
          ListTile(
            title: const Text('MERCHANT PROFILE'),
            subtitle: const Text('Demo: Stable Kirana'),
            onTap: () => _showPersonas(context, ref),
          ),
          ListTile(
            title: const Text('Privacy & Consent'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ConsentManagementScreen())),
          ),
          const Divider(),
          const ListTile(
            title: Text('ABOUT'),
            subtitle: Text('Version 1.0.0\nBuilt on Paytm Prism Swarm concept'),
          ),
        ],
      ),
    );
  }

  void _showPersonas(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Switch persona (demo)')),
            ListTile(
              title: const Text('Stable Kirana'),
              onTap: () {
                ref.read(personaKeyProvider.notifier).state = 'stable_kirana';
                ref.invalidate(personaBundleProvider);
                Navigator.pop(ctx);
              },
            ),
            const ListTile(
              title: Text('More personas: add JSON in assets/demo/personas/'),
              subtitle: Text('Only stable_kirana bundled in this demo'),
            ),
          ],
        ),
      ),
    );
  }
}
