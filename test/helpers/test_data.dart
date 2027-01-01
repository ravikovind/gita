import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:gita/data/repositories/repository.dart';

/// Deterministic, minimal chapter/shloka fixtures for widget & bloc tests —
/// avoids depending on the real (large) bundled `gita/*.json` assets.
const testShloka = Shloka(
  verseNumber: 47,
  shlok: 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।',
  transliteration: 'karmanye vadhikaraste ma phaleshu kadachana',
  englishmeaning: 'You have a right to perform your duty, but not to its fruits.',
  etssa: 'You have a right to perform your duty, but not to its fruits.',
  htstma: 'कर्म करने में ही तेरा अधिकार है, फलों में कभी नहीं।',
);

final testChapter = Chapter(
  chapterNumber: 2,
  versesCount: 1,
  name: 'सांख्ययोग',
  translation: 'Sankhya Yoga',
  // `ChapterExtension.title` (lib/core/utils/extenstions.dart) reads
  // `transliteration` for the English locale, `name` for Hindi.
  transliteration: 'Sankhya Yoga',
  meaning: const Meaning(en: 'Transcendental Knowledge', hi: 'सांख्य योग'),
  summary: const Meaning(en: 'Summary', hi: 'सारांश'),
  shlokas: const [testShloka],
);

/// Test double for [Repository] that returns fixed [testChapter] data
/// instantly instead of loading/merging the real bundled assets.
class FakeRepository implements Repository {
  const FakeRepository({this.chapters_ = const [], this.shouldThrow = false});

  final List<Chapter> chapters_;
  final bool shouldThrow;

  @override
  Future<List<Chapter>> chapters() async {
    if (shouldThrow) {
      throw Exception('Simulated asset load failure');
    }
    return chapters_;
  }
}
