import 'dart:io';

import 'package:bad_birdie/features/learning_hub/domain/learning_resource.dart';
import 'package:flutter_test/flutter_test.dart';

String _youtubeKey(String url) {
  final uri = Uri.parse(url);
  if (uri.host == 'youtu.be') return uri.pathSegments.first;
  final videoId = uri.queryParameters['v'];
  if (videoId != null) return videoId;
  return uri.path.toLowerCase();
}

void main() {
  final resources = parseLearningResources(
    File('assets/data/learning_resources.json').readAsStringSync(),
  );

  test('has no duplicate videos or channels', () {
    final seen = <String, String>{};
    for (final r in resources) {
      final key = _youtubeKey(r.url);
      expect(
        seen.containsKey(key),
        isFalse,
        reason: '"${r.title}" duplicates "${seen[key]}" ($key)',
      );
      seen[key] = r.title;
    }
  });

  test('every language has a flag', () {
    for (final r in resources) {
      for (final code in [r.language, ...r.subtitles]) {
        expect(
          learningLanguages.containsKey(code),
          isTrue,
          reason: '"${r.title}" uses unknown language "$code"',
        );
      }
    }
  });

  test('every resource is described in all app languages', () {
    for (final r in resources) {
      for (final lang in ['en', 'de', 'vi']) {
        expect(
          r.descriptions[lang],
          isNotEmpty,
          reason: '"${r.title}" is missing a "$lang" description',
        );
      }
    }
  });
}
