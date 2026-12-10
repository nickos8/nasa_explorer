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
}
