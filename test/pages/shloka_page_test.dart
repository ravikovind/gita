import 'package:flutter_test/flutter_test.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/pages/shloka.dart';
import 'package:gita/widgets/not_found.dart';

import '../helpers/pump_helpers.dart';
import '../helpers/test_data.dart';

void main() {
  testWidgets('ShlokaPage shows the verse transliteration for a known verse', (
    tester,
  ) async {
    final bloc = GitaBloc(repository: FakeRepository(chapters_: [testChapter]))
      ..add(Chapters());
    await pumpRouted(
      tester,
      const ShlokaPage(chapter: 2, verse: 47),
      gitaBloc: bloc,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('karmanye'), findsWidgets);
    expect(find.byType(NotFound), findsNothing);
  });

  testWidgets('ShlokaPage shows NotFound for an unknown verse', (
    tester,
  ) async {
    final bloc = GitaBloc(repository: FakeRepository(chapters_: [testChapter]))
      ..add(Chapters());
    await pumpRouted(
      tester,
      const ShlokaPage(chapter: 2, verse: 999),
      gitaBloc: bloc,
    );
    await tester.pumpAndSettle();

    expect(find.byType(NotFound), findsOneWidget);
  });
}
