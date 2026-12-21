import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/main.dart';
import 'package:nasa_explorer/sample_apods.dart';

import 'fakes/fake_apod_service.dart';

void main() {
  // The whole app, with a fake service: no internet needed.
  testWidgets('app starts and shows the APOD', (tester) async {
    await tester.pumpWidget(
      MyApp(
        service: FakeApodService([
          [sampleImageApod],
        ]),
      ),
    );
    await tester.pump(); // fake answers -> APOD

    expect(
      find.text('Carina Nebula Complex from Roman Space Telescope'),
      findsOneWidget,
    );
  });
}
