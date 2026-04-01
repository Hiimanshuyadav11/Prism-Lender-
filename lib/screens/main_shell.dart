import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/palette.dart';
import '../providers/app_providers.dart';
import 'home/home_screen.dart' show HomeScreen;
import 'loans/loan_history_screen.dart';
import 'profile/profile_tab_screen.dart';
import 'voice/voice_assistant_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final online = ref.watch(isOnlineProvider).value ?? true;
    final pages = [
      HomeScreen(onSwitchTab: (i) => setState(() => _index = i)),
      const VoiceAssistantScreen(),
      const LoanHistoryScreen(),
      const ProfileTabScreen(),
    ];

    return Stack(
      children: [
        Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: NavigationBar(
            height: 56,
            selectedIndex: _index,
            indicatorColor: PrismPalette.primary.withValues(alpha: 0.2),
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
              NavigationDestination(icon: Icon(Icons.mic_none), selectedIcon: Icon(Icons.mic), label: 'Voice'),
              NavigationDestination(icon: Icon(Icons.credit_card_outlined), selectedIcon: Icon(Icons.credit_card), label: 'Loans'),
              NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ),
        if (!online)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Material(
              color: PrismPalette.warning.withValues(alpha: 0.95),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.cloud_off, size: 18, color: PrismPalette.secondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Offline Mode — cached data',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: PrismPalette.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
