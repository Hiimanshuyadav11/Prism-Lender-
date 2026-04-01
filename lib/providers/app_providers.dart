import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/demo_repository.dart';
import '../data/models/persona_bundle.dart';

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final demoRepositoryProvider = Provider<DemoRepository>((ref) => DemoRepository());

final personaKeyProvider = StateProvider<String>((ref) => 'stable_kirana');

final personaBundleProvider = FutureProvider<PersonaBundle>((ref) async {
  final key = ref.watch(personaKeyProvider);
  final repo = ref.watch(demoRepositoryProvider);
  return repo.loadPersona(key);
});

bool _isOnline(List<ConnectivityResult> results) {
  if (results.isEmpty) return false;
  return !results.contains(ConnectivityResult.none);
}

final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  final initial = await c.checkConnectivity();
  yield _isOnline(initial);
  yield* c.onConnectivityChanged.map(_isOnline);
});
