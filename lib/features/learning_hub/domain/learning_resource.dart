import 'dart:convert';

import 'package:flutter/services.dart';

enum LearningCategory { footwork, technique, tactics, fitness, proMatches }

const learningLanguages = <String, ({String flag, String name})>{
  'en': (flag: '🇬🇧', name: 'English'),
  'de': (flag: '🇩🇪', name: 'Deutsch'),
  'vi': (flag: '🇻🇳', name: 'Tiếng Việt'),
  'ja': (flag: '🇯🇵', name: '日本語'),
  'zh': (flag: '🇨🇳', name: '中文'),
  'ko': (flag: '🇰🇷', name: '한국어'),
  'id': (flag: '🇮🇩', name: 'Bahasa Indonesia'),
  'ms': (flag: '🇲🇾', name: 'Bahasa Melayu'),
};

class LearningResource {
  const LearningResource({
    required this.title,
    required this.descriptions,
    required this.url,
    required this.category,
    required this.language,
    this.subtitles = const [],
  });

  factory LearningResource.fromJson(Map<String, dynamic> json) {
    return LearningResource(
      title: json['title'] as String,
      descriptions: Map<String, String>.from(json['descriptions'] as Map),
      url: json['url'] as String,
      category: LearningCategory.values.byName(json['category'] as String),
      language: json['language'] as String,
      subtitles:
          (json['subtitles'] as List<dynamic>?)?.cast<String>() ?? const [],
    );
  }

  final String title;
  final Map<String, String> descriptions;
  final String url;
  final LearningCategory category;
  final String language;

  /// Creator-uploaded subtitles only, not YouTube auto-captions.
  final List<String> subtitles;

  bool get isChannel => url.contains('youtube.com/@');

  String localizedDescription(String languageCode) =>
      descriptions[languageCode] ?? descriptions['en'] ?? '';
}

List<LearningResource> parseLearningResources(String raw) {
  final data = jsonDecode(raw) as Map<String, dynamic>;
  final list = data['resources'] as List<dynamic>;
  return list
      .map((e) => LearningResource.fromJson(e as Map<String, dynamic>))
      .toList();
}

Future<List<LearningResource>> loadLearningResources() async {
  final raw = await rootBundle.loadString(
    'assets/data/learning_resources.json',
  );
  return parseLearningResources(raw);
}
