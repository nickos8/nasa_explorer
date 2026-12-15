import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/html_to_text.dart';

void main() {
  test('removes tags and keeps the text', () {
    expect(
      htmlToText('<a href="x">Marcin</a> and <em>NASA</em>'),
      'Marcin and NASA',
    );
  });

  test('decodes named and numeric entities', () {
    expect(
      htmlToText('Stars &amp; dust, what&#8217;s there'),
      'Stars & dust, what’s there',
    );
  });

  test('collapses spaces and line breaks', () {
    expect(htmlToText('  one\n   two  '), 'one two');
  });
}
