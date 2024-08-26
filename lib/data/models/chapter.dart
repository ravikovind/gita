import 'package:equatable/equatable.dart';
import 'package:gita/data/models/shloka.dart';
import 'package:string_contains/string_contains.dart';

/// [Chapter] class is used to represent a chapter in the Bhagavad Gita.
class Chapter extends Equatable {
  const Chapter({
    this.chapterNumber,
    this.versesCount,
    this.name,
    this.meaning,
    this.summary,
    this.translation,
    this.transliteration,
    this.shlokas = const <Shloka>[],
  });

  /// [chapterNumber] is the chapter number of the chapter.
  final int? chapterNumber;

  /// [versesCount] is the number of verses in the chapter.
  final int? versesCount;

  /// [name] is the name of the chapter.
  final String? name;

  /// [meaning] is the meaning of the chapter.
  final Meaning? meaning;

  /// [summary] is the summary of the chapter.
  final Meaning? summary;

  /// [translation] is the translation of the chapter.
  final String? translation;

  /// [transliteration] is the transliteration of the chapter.
  final String? transliteration;

  /// [shlokas] is the list of verses in the chapter.
  final List<Shloka> shlokas;

  /// [fromJson] method converts the json data to [Chapter] object.
  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
        chapterNumber: int.tryParse('${json["chapter_number"]}'),
        versesCount: int.tryParse('${json["verses_count"]}'),
        name: json["name"]?.toString(),
        meaning: Meaning.fromJson(json["meaning"] ?? {}),
        summary: Meaning.fromJson(json["summary"] ?? {}),
        translation: json["translation"],
        transliteration: json["transliteration"],
        shlokas: List<Shloka>.from(
          json["shlokas"]?.map((x) => Shloka.fromJson(x)) ?? <Shloka>[],
        ),
      );

  /// [toJson] method converts the [Chapter] object to json data.
  Map<String, dynamic> toJson() => {
        "chapter_number": chapterNumber,
        "verses_count": versesCount,
        "name": name,
        "meaning": meaning?.toJson(),
        "summary": summary?.toJson(),
        "translation": translation,
        "transliteration": transliteration,
        "shlokas": shlokas.map((x) => x.toJson()).toList(),
      };

  /// [copyWith] method is used to create a copy of the [Chapter] object with the
  /// provided values.

  Chapter copyWith({
    int? chapterNumber,
    int? versesCount,
    String? name,
    Meaning? meaning,
    Meaning? summary,
    String? translation,
    String? transliteration,
    List<Shloka>? shlokas,
  }) =>
      Chapter(
        chapterNumber: chapterNumber ?? this.chapterNumber,
        versesCount: versesCount ?? this.versesCount,
        name: name ?? this.name,
        meaning: meaning ?? this.meaning,
        summary: summary ?? this.summary,
        translation: translation ?? this.translation,
        transliteration: transliteration ?? this.transliteration,
        shlokas: shlokas ?? this.shlokas,
      );

  @override
  List<Object?> get props => [
        chapterNumber,
        versesCount,
        name,
        meaning,
        summary,
        translation,
        transliteration,
        shlokas,
      ];
}

class Meaning extends Equatable {
  const Meaning({
    this.en,
    this.hi,
  });

  final String? en;
  final String? hi;

  factory Meaning.fromJson(Map<String, dynamic> json) => Meaning(
        en: json["en"]?.toString()..notNullValue,
        hi: json["hi"]?.toString().notNullValue,
      );

  Map<String, dynamic> toJson() => {
        "en": en,
        "hi": hi,
      };

  @override
  List<Object?> get props => [
        en,
        hi,
      ];
}
