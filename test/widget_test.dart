import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prism_lender/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App builds', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_complete': true});
    await tester.pumpWidget(const ProviderScope(child: PrismLenderApp()));
    await tester.pump();
    expect(find.textContaining('PRISM'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
  });
}
