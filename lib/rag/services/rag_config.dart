import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Dynamic RAG domain knowledge (glossary bios, concept synonyms, and
/// Hinglish markers) loaded from `gita/rag_config.json`.
///
/// Falls back cleanly to built-in defaults in tests or if the asset is absent.
class RagConfig {
  RagConfig._();

  static Map<String, String> _glossary = _defaultGlossary;
  static Map<String, List<String>> _synonyms = _defaultSynonyms;
  static Set<String> _hinglishMarkers = _defaultHinglishMarkers;
  static bool _loaded = false;

  static bool get isLoaded => _loaded;
  static Map<String, String> get glossary => _glossary;
  static Map<String, List<String>> get synonyms => _synonyms;
  static Set<String> get hinglishMarkers => _hinglishMarkers;

  /// Loads `gita/rag_config.json` from Flutter assets (idempotent).
  static Future<void> loadFromAssets({
    String assetPath = 'gita/rag_config.json',
  }) async {
    if (_loaded) return;
    try {
      final raw = await rootBundle.loadString(assetPath);
      loadFromJsonString(raw);
    } catch (_) {
      // Keep built-in defaults when asset is unavailable (e.g. unit tests).
    }
  }

  /// Parses JSON config and merges/replaces runtime tables.
  static void loadFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) return;

    final rawGlossary = decoded['glossary'];
    if (rawGlossary is Map) {
      final next = <String, String>{..._defaultGlossary};
      for (final entry in rawGlossary.entries) {
        final k = entry.key.toString().trim().toLowerCase();
        final v = entry.value.toString().trim();
        if (k.isNotEmpty && v.isNotEmpty) {
          next[k] = v;
        }
      }
      _glossary = Map<String, String>.unmodifiable(next);
    }

    final rawSynonyms = decoded['synonyms'];
    if (rawSynonyms is Map) {
      final next = <String, List<String>>{..._defaultSynonyms};
      for (final entry in rawSynonyms.entries) {
        final k = entry.key.toString().trim().toLowerCase();
        if (k.isEmpty || entry.value is! List) continue;
        final vals = (entry.value as List<dynamic>)
            .map((e) => e.toString().trim().toLowerCase())
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
        if (vals.isNotEmpty) {
          next[k] = vals;
        }
      }
      _synonyms = Map<String, List<String>>.unmodifiable(next);
    }

    final rawMarkers = decoded['hinglish_markers'];
    if (rawMarkers is List) {
      final next = <String>{
        ..._defaultHinglishMarkers,
        ...rawMarkers
            .map((e) => e.toString().trim().toLowerCase())
            .where((e) => e.isNotEmpty),
      };
      _hinglishMarkers = Set<String>.unmodifiable(next);
    }

    _loaded = true;
  }

  static void resetDefaults() {
    _glossary = _defaultGlossary;
    _synonyms = _defaultSynonyms;
    _hinglishMarkers = _defaultHinglishMarkers;
    _loaded = false;
  }

  static const Map<String, String> _defaultGlossary = <String, String>{
    'arjuna':
        'Arjuna (अर्जुन / Partha / Kaunteya): A Pandava warrior prince and close friend/disciple of Lord Krishna. Overwhelmed by grief at fighting his own teachers and relatives at Kurukshetra, he seeks Krishna\'s counsel (BG 1.28-47, BG 2.7).',
    'krishna':
        'Lord Krishna (कृष्ण / Bhagavan): The Supreme Being and Arjuna\'s charioteer and spiritual teacher who delivers the Bhagavad Gita on the battlefield of Kurukshetra.',
    'keshava':
        'Keshava (केशव / Kesava): A sacred name of Lord Krishna, frequently used by Arjuna when addressing Krishna in the Gita.',
    'kesava':
        'Keshava (केशव / Kesava): A sacred name of Lord Krishna, frequently used by Arjuna when addressing Krishna in the Gita.',
    'madhava':
        'Madhava (माधव): A name of Lord Krishna, frequently used by Arjuna in the Bhagavad Gita.',
    'govinda':
        'Govinda (गोविन्द): A name of Lord Krishna, used by Arjuna in the Bhagavad Gita.',
    'partha':
        'Partha (पार्थ): A name of Arjuna ("son of Pritha/Kunti"), used by Lord Krishna when addressing Arjuna.',
    'sanjaya':
        'Sanjaya (सञ्जय): King Dhritarashtra\'s minister and charioteer, blessed with divine vision by sage Vyasa to narrate the Bhagavad Gita.',
    'dhritarashtra':
        'Dhritarashtra (धृतराष्ट्र): The blind king of Hastinapura and father of the Kauravas, to whom Sanjaya narrates the Bhagavad Gita (BG 1.1).',
    'kurukshetra':
        'Kurukshetra (कुरुक्षेत्र): The sacred battlefield (Dharmakshetra) where the Pandavas and Kauravas assembled and Lord Krishna spoke the Bhagavad Gita (BG 1.1).',
    'bhishma':
        'Bhishma (भीष्म): Grand-uncle of both the Pandavas and Kauravas and commander of the Kaurava army at the start of the war.',
    'drona':
        'Drona (द्रोणाचार्य): Royal teacher of archery and warfare to both the Pandavas and Kauravas, fighting on the Kaurava side.',
    'draupadi':
        'Draupadi (द्रौपदी): Daughter of King Drupada and queen/wife of the five Pandava brothers. The Gita mentions her five sons ("Draupadeyas") fighting on the Pandava side (BG 1.6, BG 1.18).',
    'duryodhana':
        'Duryodhana (दुर्योधन): Eldest son of King Dhritarashtra and leader of the Kauravas, whose refusal to yield the Pandavas\' kingdom led to the Kurukshetra war (BG 1.2).',
    'yudhishthira':
        'Yudhishthira (युधिष्ठिर): Eldest of the five Pandava brothers, renowned for righteousness (dharma), who blew the conch Anantavijaya (BG 1.16).',
    'bhima':
        'Bhima (भीम): Second of the five Pandava brothers, famed for immense strength, who blew the great conch Paundra (BG 1.15).',
    'abhimanyu':
        'Abhimanyu (अभिमन्यु / Saubhadra): Valiant young son of Arjuna and Subhadra fighting on the Pandava side (BG 1.6, BG 1.18).',
    'vyasa':
        'Vyasa (वेदव्यास): Great sage and author of the Mahabharata who granted Sanjaya divine vision to narrate the Bhagavad Gita (BG 18.75).',
    'karna':
        'Karna (कर्ण): Mighty warrior and loyal friend of Duryodhana fighting on the Kaurava side (BG 1.8).',
    'dharma':
        'Dharma (धर्म): Righteous duty, moral order, and one\'s true responsibility (svadharma) according to nature and stage of life.',
    'karma':
        'Karma (कर्म): Action or prescribed duty. Karma Yoga teaches performing one\'s duty selflessly without attachment to results (BG 2.47-48).',
    'nishkama':
        'Nishkama Karma (निष्काम कर्म): Selfless action performed as duty without craving or clinging to personal fruits/outcomes (BG 2.47, BG 3.19).',
    'bhakti':
        'Bhakti Yoga (भक्ति योग): The path of loving devotion, trust, and surrender to the Supreme Lord (BG 9.26, BG 12.2, BG 18.66).',
    'jnana':
        'Jnana Yoga (ज्ञान योग): The path of spiritual knowledge and discriminating wisdom between the eternal Self (Atman) and the temporary body/world.',
    'atman':
        'Atman (आत्मा): The eternal, unborn, indestructible Self within every living being, distinct from the physical body (BG 2.20-23).',
    'sthitaprajna':
        'Sthitaprajna (स्थितप्रज्ञ): A person of steady wisdom who stays calm and balanced in pleasure and pain, free from selfish desire and fear (BG 2.55-56).',
    'moksha':
        'Moksha (मोक्ष): Spiritual liberation from the cycle of birth, death, and suffering through knowledge, selfless action, and devotion.',
    'gunas':
        'Three Gunas (त्रिगुण): Sattva (harmony/purity/clarity), Rajas (passion/restless activity), and Tamas (inertia/darkness/ignorance) — qualities of material nature (Ch 14).',
    'sattva':
        'Sattva (सत्त्व): The guna of clarity, calmness, goodness, and wisdom.',
    'rajas':
        'Rajas (रजस्): The guna of passion, craving, restlessness, and driven activity.',
    'tamas':
        'Tamas (तमस्): The guna of inertia, lethargy, confusion, and ignorance.',
  };

  static const Map<String, List<String>> _defaultSynonyms =
      <String, List<String>>{
    'anxiety': ['peace', 'fear', 'mind', 'equanimity', 'calm', 'steady', 'worry', 'grief'],
    'anxious': ['peace', 'fear', 'mind', 'equanimity', 'calm', 'worry', 'grief'],
    'stress': ['peace', 'equanimity', 'mind', 'calm', 'attachment', 'fruits', 'detachment'],
    'stressed': ['peace', 'equanimity', 'mind', 'calm', 'attachment', 'fruits'],
    'depression': ['grief', 'sorrow', 'despair', 'delusion', 'arise', 'steady', 'peace'],
    'depressed': ['grief', 'sorrow', 'despair', 'delusion', 'peace'],
    'sad': ['grief', 'sorrow', 'lament', 'peace', 'equanimity'],
    'fear': ['fearless', 'abhaya', 'courage', 'death', 'refuge'],
    'dar': ['fear', 'fearless', 'courage', 'refuge', 'भय'],
    'anger': ['wrath', 'krodha', 'desire', 'lust', 'delusion', 'mind', 'क्रोध'],
    'angry': ['wrath', 'krodha', 'anger', 'desire', 'mind', 'क्रोध'],
    'krodh': ['anger', 'wrath', 'krodha', 'desire', 'क्रोध'],
    'gussa': ['anger', 'wrath', 'krodha', 'क्रोध'],
    'work': ['action', 'duty', 'karma', 'fruits', 'results', 'कर्म'],
    'job': ['action', 'duty', 'karma', 'fruits', 'swadharma'],
    'karma': ['action', 'duty', 'fruits', 'work', 'results', 'कर्म'],
    'duty': ['dharma', 'swadharma', 'action', 'prescribed', 'karma', 'धर्म'],
    'dharma': ['duty', 'righteousness', 'swadharma', 'धर्म'],
    'results': ['fruits', 'attachment', 'desire', 'action', 'karma'],
    'fail': ['success', 'failure', 'equanimity', 'fruits', 'attachment'],
    'failure': ['success', 'equanimity', 'fruits', 'detachment', 'steady'],
    'focus': ['mind', 'meditation', 'yoga', 'practice', 'restless', 'detachment'],
    'meditation': ['dhyana', 'yoga', 'mind', 'concentration', 'steady', 'ध्यान'],
    'mind': ['manas', 'restless', 'practice', 'detachment', 'control', 'steady', 'मन'],
    'man': ['mind', 'manas', 'restless', 'control', 'मन'],
    'soul': ['atman', 'self', 'eternal', 'unborn', 'indestructible', 'body', 'आत्मा'],
    'atma': ['soul', 'atman', 'self', 'eternal', 'आत्मा'],
    'death': ['soul', 'atman', 'body', 'birth', 'eternal', 'grieve', 'मृत्यु'],
    'mrityu': ['death', 'soul', 'atman', 'eternal', 'मृत्यु'],
    'peace': ['shanti', 'equanimity', 'desireless', 'steady', 'happiness', 'शांति'],
    'shanti': ['peace', 'equanimity', 'calm', 'शांति'],
    'devotion': ['bhakti', 'surrender', 'love', 'worship', 'refuge', 'भक्ति'],
    'bhakti': ['devotion', 'surrender', 'love', 'worship', 'refuge', 'भक्ति'],
    'surrender': ['refuge', 'sharan', 'abandon', 'devotion', 'bhakti', 'शरण'],
    'sharan': ['surrender', 'refuge', 'abandon', 'शरण'],
    'desire': ['kama', 'lust', 'attachment', 'anger', 'greed', 'वासना'],
    'attachment': ['desire', 'bondage', 'fruits', 'equanimity', 'detachment', 'आसक्ति'],
    'love': ['devotion', 'bhakti', 'dear', 'friend', 'compassion', 'प्रेम'],
    'happiness': ['joy', 'bliss', 'peace', 'contentment', 'sukha', 'आनंद'],
    'sukha': ['happiness', 'joy', 'peace', 'pleasure', 'सुख'],
    'dukh': ['sorrow', 'grief', 'suffering', 'pain', 'दुःख'],
    'knowledge': ['jnana', 'wisdom', 'intellect', 'truth', 'self', 'ज्ञान'],
    'jnana': ['knowledge', 'wisdom', 'intellect', 'truth', 'ज्ञान'],
    'gyan': ['knowledge', 'wisdom', 'jnana', 'ज्ञान'],
    'ego': ['ahankara', 'pride', 'doer', 'humility', 'अहंकार'],
    'ahankar': ['ego', 'pride', 'ahankara', 'doer', 'अहंकार'],
    'moksha': ['liberation', 'freedom', 'birth', 'death', 'supreme', 'मोक्ष'],
    'sthitaprajna': [
      'sthitaprajnasya',
      'sthitadhih',
      'steady',
      'wisdom',
      'prajna',
      'स्थितप्रज्ञ',
    ],
  };

  static const Set<String> _defaultHinglishMarkers = <String>{
    'kya',
    'kaise',
    'kyun',
    'kyu',
    'kaun',
    'kab',
    'kahan',
    'hai',
    'hain',
    'tha',
    'thi',
    'hota',
    'hoti',
    'kare',
    'karna',
    'karu',
    'batao',
    'samjhao',
    'mujhe',
    'mera',
    'meri',
    'mere',
    'apna',
    'nahi',
    'nhi',
    'krodh',
    'gussa',
    'dar',
    'shanti',
    'gyan',
    'yuddh',
    'lag',
    'raha',
    'rahi',
    'matlab',
    'mein',
  };
}
