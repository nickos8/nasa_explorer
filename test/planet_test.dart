import 'package:flutter_test/flutter_test.dart';

class Planet {
  Planet({required this.name, this.nickname});

  final String name;
  final String? nickname;
}

void main() {
  test('Neptune has no nickname', () {
    final neptune = Planet(name: 'Neptune');

    expect(neptune.name, 'Neptune');
    expect(neptune.nickname, isNull);
  });
}
