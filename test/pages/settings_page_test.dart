import 'package:flutter_test/flutter_test.dart';
import 'package:gita/pages/settings.dart';

import '../helpers/pump_helpers.dart';

void main() {
  testWidgets('SettingsPage renders without the real GitaBloc data', (
    tester,
  ) async {
    await pumpRouted(tester, const SettingsPage());
    await tester.pump();

    expect(find.text('Settings'), findsOneWidget);
  });
}
