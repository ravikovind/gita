import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gita/gita/gita_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../helpers/in_memory_storage.dart';
import '../helpers/test_data.dart';

void main() {
  // Fresh storage per test — HydratedBloc persists under a storage token
  // shared by every GitaBloc instance, so a leftover write from one test
  // would otherwise hydrate into the next.
  setUp(() => HydratedBloc.storage = InMemoryStorage());

  group('GitaBloc', () {
    blocTest<GitaBloc, GitaState>(
      'Chapters loads and emits the repository chapters',
      build: () => GitaBloc(
        repository: FakeRepository(chapters_: [testChapter]),
      ),
      act: (bloc) => bloc.add(Chapters()),
      expect: () => [
        predicate<GitaState>((s) => s.busy && s.error == null),
        predicate<GitaState>(
          (s) => !s.busy && s.chapters.length == 1 && s.error == null,
        ),
      ],
    );

    blocTest<GitaBloc, GitaState>(
      'Chapters surfaces the error instead of silently swallowing it',
      build: () => GitaBloc(
        repository: const FakeRepository(shouldThrow: true),
      ),
      act: (bloc) => bloc.add(Chapters()),
      expect: () => [
        predicate<GitaState>((s) => s.busy),
        predicate<GitaState>(
          (s) => !s.busy && s.chapters.isEmpty && s.error != null,
        ),
      ],
    );

    blocTest<GitaBloc, GitaState>(
      'MarkedAsRead records all verse numbers for the chapter',
      build: () => GitaBloc(repository: const FakeRepository()),
      act: (bloc) => bloc.add(MarkedAsRead(testChapter)),
      expect: () => [
        predicate<GitaState>((s) => s.completed[2]?.contains(47) ?? false),
      ],
    );

    blocTest<GitaBloc, GitaState>(
      'MarkedAsUnRead clears the chapter from completed',
      build: () => GitaBloc(repository: const FakeRepository()),
      seed: () => GitaState(completed: {2: const [47]}),
      act: (bloc) => bloc.add(
        MarkedAsUnRead(testChapter.copyWith(shlokas: const [])),
      ),
      expect: () => [
        predicate<GitaState>((s) => !s.completed.containsKey(2)),
      ],
    );
  });
}
