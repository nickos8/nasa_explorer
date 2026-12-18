import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod_loader.dart';
import 'package:nasa_explorer/sample_apods.dart';

import 'fakes/fake_apod_service.dart';

// A shortcut: put ApodLoader on screen with the fake service we choose.
// Every test in this file uses it, so we write it once.
Future<void> pumpLoader(WidgetTester tester, FakeApodService service) {
  return tester.pumpWidget(MaterialApp(home: ApodLoader(service: service)));
}

void main() {
  // TEST 1: right after the screen appears, it's LOADING.
  testWidgets('shows a spinner while loading', (tester) async {
    // The fake will succeed, but we look BEFORE its answer arrives.
    await pumpLoader(
      tester,
      FakeApodService([
        [sampleImageApod],
      ]),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  // TEST 2: once the fake answers, the APOD replaces the spinner.
  testWidgets('shows the APOD when loading succeeds', (tester) async {
    await pumpLoader(
      tester,
      FakeApodService([
        [sampleImageApod],
      ]),
    );

    // pump() = "draw the next frame". By now the fake's answer has arrived
    // and setState has run, so this frame shows the APOD.
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(sampleImageApod.title), findsOneWidget);
  });
}
