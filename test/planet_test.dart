import 'package:flutter_test/flutter_test.dart';

class Planet {
  Planet({required this.name, this.nickname});

  final String name;
  final String? nickname;
}

Future<Planet> fetchMars() async {
  await Future.delayed(Duration(milliseconds: 100));
  return Planet(name: 'Mars', nickname: 'the Red Planet');
}

void main() {
  test('Neptune has no nickname', () {
    final neptune = Planet(name: 'Neptune');

    expect(neptune.name, 'Neptune');
    expect(neptune.nickname, isNull);
  });

  test('fetchMars returns Mars with a nickname', () async {
    final mars = await fetchMars();

    expect(mars.name, 'Mars');
    expect(mars.nickname, 'the Red Planet');
  });

  test('a map finds a value by its key', () {
    final Map<String, String> mars = {
      'name': 'Mars',
      'nickname': 'the Red Planet',
    };

    expect(mars['nickname'], 'the Red Planet');
  });
}
