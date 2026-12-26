import 'package:flutter_test/flutter_test.dart';
import 'package:gita/pages/download.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('DownloadPage renders live platform cards', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DownloadPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bhagavad Gita: Hindi, EN & AI'), findsOneWidget);
    expect(find.text('Android'), findsOneWidget);
    expect(find.text('Linux'), findsOneWidget);
    expect(find.text('Windows'), findsOneWidget);
    expect(find.text('Web'), findsOneWidget);
  });
}
