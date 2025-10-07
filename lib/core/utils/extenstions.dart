import 'package:flutter/material.dart';
import 'package:gita/data/models/chapter.dart';
import 'package:gita/data/models/shloka.dart';

extension MeaningExtension on Meaning {
  String meaning(Locale locale) {
    switch (locale.languageCode) {
      case 'hi':
        return hi ?? '';
      default:
        return en ?? '';
    }
  }
}

extension ChapterExtension on Chapter {
  String title(Locale locale) {
    switch (locale.languageCode) {
      case 'hi':
        return name?.toString() ?? '';
      default:
        return '${transliteration?.toString() ?? ''}\n[${translation?.toString() ?? ''}]';
    }
  }
}

extension ShlokaExtension on Shloka {
  String metaOf(Locale locale) {
    switch (locale.languageCode) {
      case 'hi':
        return metahi?.toString() ?? '';
      default:
        return meta?.toString() ?? '';
    }
  }
}

/// extension for [Locale]
extension LocaleExtension on Locale {
  String get languageCodeInEnglish {
    switch (languageCode) {
      case 'hi':
        return 'हिंदी';
      case 'en':
        return 'English';
      default:
        return 'Unknown';
    }
  }
}

/// extension for [String]
extension StringExtension on String {
  String get capitalize {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
