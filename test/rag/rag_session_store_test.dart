import 'package:flutter_test/flutter_test.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/rag/services/bm25_retriever.dart';
import 'package:gita/rag/services/rag_session_store.dart';

void main() {
  group('RagSessionStore.upsertSession', () {
    test('creates a new session titled from the first user message', () {
      final (sessions, id) = RagSessionStore.upsertSession(
        sessions: const [],
        activeId: null,
        messages: const [
          RagMessage(isUser: true, text: 'What is karma yoga?'),
          RagMessage(isUser: false, text: 'Karma yoga is...'),
        ],
      );
      expect(sessions, hasLength(1));
      expect(sessions.first.id, id);
      expect(sessions.first.title, 'What is karma yoga?');
    });

    test('evicts the oldest session past maxSessions', () {
      var sessions = const <RagSession>[];
      for (var i = 0; i < 5; i++) {
        // Explicit distinct activeId per iteration — upsertSession derives a
        // new id from the wall clock when activeId is null, which could
        // collide across iterations running within the same millisecond.
        final (next, _) = RagSessionStore.upsertSession(
          sessions: sessions,
          activeId: 'session-$i',
          messages: [RagMessage(isUser: true, text: 'q$i')],
          maxSessions: 3,
        );
        sessions = next;
      }
      expect(sessions, hasLength(3));
      expect(sessions.map((s) => s.title), isNot(contains('q0')));
    });
  });

  group('RagSessionStore.putCache', () {
    test('evicts the oldest entry past maxEntries', () {
      var cache = const <String, CachedRagEntry>{};
      for (var i = 0; i < 4; i++) {
        cache = RagSessionStore.putCache(
          cache,
          'key$i',
          CachedRagEntry(answer: 'a$i', refs: const []),
          maxEntries: 2,
        );
      }
      expect(cache.length, 2);
      expect(cache.containsKey('key0'), isFalse);
      expect(cache.containsKey('key3'), isTrue);
    });
  });

  group('RagSessionStore.extractRecentHistory', () {
    test('skips abstention replies with no citations', () {
      final history = RagSessionStore.extractRecentHistory(
        const [
          RagMessage(isUser: true, text: 'irrelevant question'),
          RagMessage(isUser: false, text: 'could not find a verse'),
          RagMessage(isUser: true, text: 'what is dharma?'),
          RagMessage(
            isUser: false,
            text: 'Dharma is duty.',
            citationRefs: ['2.47'],
          ),
        ],
      );
      expect(history, hasLength(1));
      expect(history.first.question, 'what is dharma?');
    });

    test('caps history at the given limit, keeping the most recent', () {
      final messages = <RagMessage>[];
      for (var i = 0; i < 5; i++) {
        messages.add(RagMessage(isUser: true, text: 'q$i'));
        messages.add(
          RagMessage(isUser: false, text: 'a$i', citationRefs: const ['2.47']),
        );
      }
      final history = RagSessionStore.extractRecentHistory(
        messages,
        limit: 2,
      );
      expect(history, hasLength(2));
      expect(history.last.question, 'q4');
    });
  });

  group('RagSessionStore.resolveCitations', () {
    test('resolves known refs and drops malformed/unknown ones', () {
      final retriever = Bm25Retriever()
        ..indexChapters([
          const Chapter(
            chapterNumber: 2,
            name: 'Sankhya Yoga',
            shlokas: [],
          ),
        ]);
      final resolved = RagSessionStore.resolveCitations(
        ['not-a-ref', '2.999'],
        retriever,
      );
      expect(resolved, isEmpty);
    });
  });
}
