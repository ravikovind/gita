import 'package:flutter_test/flutter_test.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:gita/pages/chapter.dart';
import 'package:gita/widgets/not_found.dart';

import '../helpers/pump_helpers.dart';
import '../helpers/test_data.dart';

void main() {
  testWidgets('ChapterPage shows the chapter title once chapters are loaded', (
    tester,
  ) async {
    final bloc = GitaBloc(repository: FakeRepository(chapters_: [testChapter]))
      ..add(Chapters());
    await pumpRouted(tester, const ChapterPage(chapter: 2), gitaBloc: bloc);
    await tester.pumpAndSettle();

    expect(find.textContaining('Sankhya Yoga'), findsWidgets);
    expect(find.byType(NotFound), findsNothing);
  });

  testWidgets('ChapterPage shows NotFound for an unknown chapter number', (
    tester,
  ) async {
    final bloc = GitaBloc(repository: FakeRepository(chapters_: [testChapter]))
      ..add(Chapters());
    await pumpRouted(tester, const ChapterPage(chapter: 99), gitaBloc: bloc);
    await tester.pumpAndSettle();

    expect(find.byType(NotFound), findsOneWidget);
  });
}
