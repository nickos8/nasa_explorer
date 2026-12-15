import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/sample_apods.dart';

void main() {
  test('image sample has a picture URL', () {
    expect(sampleImageApod.mediaType, 'image');
    expect(sampleImageApod.imageUrl, contains('w=1200'));
  });

  test('video sample has no picture URL', () {
    expect(sampleVideoApod.mediaType, 'video');
    expect(sampleVideoApod.imageUrl, isNull);
  });

  test('credit is null when not given', () {
    const apod = Apod(
      date: '2026-12-10',
      title: 'T',
      explanation: 'E',
      mediaType: 'image',
    );
    expect(apod.credit, isNull);
  });

  test('fromJson reads an image entry', () {
    final apod = Apod.fromJson({
      'date': '2026-12-13',
      'title': 'Geminid Meteors over MAGIC Telescopes',
      'media_type': 'image',
      'explanation':
          '<strong>Explanation:</strong> What&#8217;s crashing into <a href="x">Earth</a>?',
      'credit': '<a href="x">Marcin Rosadziński</a>',
      'hdurl':
          'https://assets.science.nasa.gov/content/dam/science/cds/apod/pic.jpg',
    });

    expect(apod.date, '2026-12-13');
    expect(apod.title, 'Geminid Meteors over MAGIC Telescopes');
    expect(apod.mediaType, 'image');
    expect(apod.explanation, 'What’s crashing into Earth?');
    expect(apod.credit, 'Marcin Rosadziński');
    expect(
      apod.imageUrl,
      'https://assets.science.nasa.gov/dynamicimage/assets/science/cds/apod/pic.jpg?w=1200&fit=clip',
    );
  });

  test('fromJson gives a video no imageUrl', () {
    final apod = Apod.fromJson({
      'date': '2026-12-09',
      'title': 'Gaia Discovers Thousands of Potential Exoplanets',
      'media_type': 'video',
      'explanation': 'Holiday lights?',
      'credit': 'ESA/Gaia/DPAC',
      'hdurl':
          'https://assets.science.nasa.gov/content/dam/science/cds/apod/still.jpg',
    });

    expect(apod.imageUrl, isNull);
  });

  test('fromJson turns a missing or empty credit into null', () {
    final missing = Apod.fromJson({
      'date': '2026-12-01',
      'title': 'No credit',
      'media_type': 'video',
      'explanation': 'Text',
    });
    final empty = Apod.fromJson({
      'date': '2026-12-01',
      'title': 'Empty credit',
      'media_type': 'video',
      'explanation': 'Text',
      'credit': '',
    });

    expect(missing.credit, isNull);
    expect(empty.credit, isNull);
  });

  test('every entry in the saved feed parses', () {
    final feed =
        jsonDecode(
              File('test/fixtures/apod_feed_sample.json').readAsStringSync(),
            )
            as List<dynamic>;

    final apods = feed
        .map((entry) => Apod.fromJson(entry as Map<String, dynamic>))
        .toList();

    expect(apods, hasLength(feed.length));
    for (final apod in apods) {
      expect(apod.explanation, isNot(contains('<')));
      expect(apod.explanation, isNot(startsWith('Explanation:')));
    }
  });
}
