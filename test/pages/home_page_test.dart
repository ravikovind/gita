import 'package:flutter_test/flutter_test.dart';
import 'package:gita/pages/home.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_helpers.dart';

void main() {
  testWidgets('HomePage renders the app title and a settings button', (
    tester,
  ) async {
    await pumpRouted(tester, const HomePage());
    await tester.pump();

    // Default test locale resolves AppLocalizations to English.
    expect(find.text('Srimad Bhagavad Gita'), findsOneWidget);
    // Reels + settings action buttons.
    expect(find.byType(IconButton), findsNWidgets(2));
  });
}
