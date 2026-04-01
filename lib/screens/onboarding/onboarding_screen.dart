import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/palette.dart';
import '../../providers/app_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _page = PageController();
  int _step = 0;

  String _language = 'hi';
  String _businessType = 'kirana';
  final TextEditingController _merchantId = TextEditingController(text: 'M_DEMO_001');

  bool _mic = true;
  bool _txn = true;
  bool _notify = true;

  static const _langs = [
    ('hi', 'हिंदी'),
    ('en', 'English'),
    ('ta', 'தமிழ்'),
    ('te', 'తెలుగు'),
    ('kn', 'ಕನ್ನಡ'),
    ('mr', 'मराठी'),
  ];

  static const _shops = [
    ('kirana', '🏪 Kirana / General'),
    ('restaurant', '🍛 Restaurant / Dhaba'),
    ('mithai', '🍬 Mithai / Sweets'),
    ('tailor', '✂ Tailor / Service'),
    ('chai', '☕ Chai / Street Food'),
  ];

  @override
  void dispose() {
    _page.dispose();
    _merchantId.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setBool('onboarding_complete', true);
    await prefs.setString('language', _language);
    await prefs.setString('business_type', _businessType);
    if (!mounted) return;
    context.go('/main');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shuruat')),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _page,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (i) => setState(() => _step = i),
              children: [
                _stepLanguage(),
                _stepShop(),
                _stepSoundbox(),
                _stepConsent(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ...List.generate(4, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: CircleAvatar(
                      radius: 5,
                      backgroundColor: i == _step ? PrismPalette.primary : PrismPalette.disabled,
                    ),
                  );
                }),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    if (_step < 3) {
                      _page.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
                    } else {
                      _finish();
                    }
                  },
                  child: Text(_step < 3 ? 'Next →' : 'Shuru ✓'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepLanguage() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Choose Your Language', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _langs.map((e) {
              final sel = _language == e.$1;
              return ChoiceChip(
                label: Text(e.$2),
                selected: sel,
                onSelected: (_) => setState(() => _language = e.$1),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _stepShop() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Apni dukaan ka type chunein', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        ..._shops.map((e) {
          final sel = _businessType == e.$1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: sel ? PrismPalette.primary.withValues(alpha: 0.12) : PrismPalette.surface,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => setState(() => _businessType = e.$1),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(e.$2, style: Theme.of(context).textTheme.bodyLarge),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _stepSoundbox() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text('Soundbox Jod Rahe Hain', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: PrismPalette.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.speaker_phone_rounded, size: 80, color: PrismPalette.primary),
          ),
          const SizedBox(height: 16),
          Text(
            'Yeh app aapke Soundbox ki tarah kaam karega',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _merchantId,
            decoration: const InputDecoration(
              labelText: 'Merchant ID',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepConsent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Aapki Anumati', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        _consentTile(
          '🎤 Microphone Access',
          'Voice commands ke liye zaroori hai',
          _mic,
          (v) => setState(() => _mic = v),
        ),
        _consentTile(
          '📊 Transaction Data Analysis',
          'Credit profile ke liye zaroori hai',
          _txn,
          (v) => setState(() => _txn = v),
        ),
        _consentTile(
          '🔔 Notifications',
          'Loan offers aur alerts ke liye',
          _notify,
          (v) => setState(() => _notify = v),
        ),
      ],
    );
  }

  Widget _consentTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: SwitchListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
