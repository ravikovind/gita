import 'package:gita/rag/bloc/rag_bloc.dart';
import 'package:gita/rag/models/retrieved_shloka.dart';
import 'package:gita/rag/services/bm25_retriever.dart';
import 'package:gita/rag/services/rag_prompt_builder.dart';

/// Pure session/cache bookkeeping for `RagBloc`: upserting chat sessions,
/// LRU-evicting the answer cache, extracting recent conversation history,
/// and resolving citation refs back into [RetrievedShloka]s.
///
/// Extracted out of `RagBloc` so these rules can be unit-tested and read in
/// isolation from the request/response pipeline itself.
class RagSessionStore {
  const RagSessionStore._();

  /// Inserts/updates a chat session for [messages], title-derived from the
  /// first user message, keeping at most [maxSessions] (oldest dropped).
  /// Returns the updated session list and the (possibly new) session id.
  static (List<RagSession>, String) upsertSession({
    required List<RagSession> sessions,
    required String? activeId,
    required List<RagMessage> messages,
    int maxSessions = 20,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = activeId ?? '$now';
    final firstUser = messages.cast<RagMessage?>().firstWhere(
          (m) => m?.isUser ?? false,
          orElse: () => null,
        );
    final rawTitle = firstUser?.text.trim() ?? 'New Chat';
    final title =
        rawTitle.length > 42 ? '${rawTitle.substring(0, 42)}...' : rawTitle;

    final updated = RagSession(
      id: id,
      title: title,
      updatedAtMs: now,
      messages: List<RagMessage>.of(messages),
    );

    final next = <RagSession>[
      updated,
      ...sessions.where((s) => s.id != id),
    ];
    if (next.length > maxSessions) {
      next.removeRange(maxSessions, next.length);
    }
    return (next, id);
  }

  /// Inserts [entry] under [key], moving it to most-recently-used, evicting
  /// the oldest entry once [maxEntries] is exceeded.
  static Map<String, CachedRagEntry> putCache(
    Map<String, CachedRagEntry> current,
    String key,
    CachedRagEntry entry, {
    int maxEntries = 50,
  }) {
    final next = <String, CachedRagEntry>{...current}..remove(key);
    next[key] = entry;
    while (next.length > maxEntries) {
      next.remove(next.keys.first);
    }
    return next;
  }

  /// Pulls up to [limit] most recent user/assistant turns from [messages],
  /// skipping guardrail/abstention replies (no citations) so blocked turns
  /// never pollute future retrieval or LLM conversation context.
  static List<RagHistoryTurn> extractRecentHistory(
    List<RagMessage> messages, {
    int limit = 3,
  }) {
    final turns = <RagHistoryTurn>[];
    for (var i = 0; i + 1 < messages.length; i++) {
      final userMsg = messages[i];
      final assistantMsg = messages[i + 1];
      if (userMsg.isUser &&
          !assistantMsg.isUser &&
          assistantMsg.text.trim().isNotEmpty &&
          (assistantMsg.citations.isNotEmpty ||
              assistantMsg.citationRefs.isNotEmpty)) {
        turns.add((question: userMsg.text, answer: assistantMsg.text));
        i++;
      }
    }
    if (turns.length <= limit) return turns;
    return turns.sublist(turns.length - limit);
  }

  /// Resolves `"chapter.verse"` citation [refs] back into [RetrievedShloka]s
  /// via [retriever], dropping any ref that no longer parses or resolves.
  static List<RetrievedShloka> resolveCitations(
    List<String> refs,
    Bm25Retriever retriever,
  ) {
    final resolved = <RetrievedShloka>[];
    for (final ref in refs) {
      final parts = ref.split('.');
      if (parts.length != 2) continue;
      final ch = int.tryParse(parts[0]);
      final v = int.tryParse(parts[1]);
      if (ch == null || v == null) continue;
      final item = retriever.getByReference(ch, v);
      if (item != null) resolved.add(item);
    }
    return resolved;
  }
}
