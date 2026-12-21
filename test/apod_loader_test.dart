import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod_loader.dart';
import 'package:nasa_explorer/sample_apods.dart';
import 'package:nasa_explorer/apod.dart';

import 'fakes/fake_apod_service.dart';

// Shows ApodLoader with the given fake service.
Future<void> pumpLoader(WidgetTester tester, FakeApodService service) {
  return tester.pumpWidget(MaterialApp(home: ApodLoader(service: service)));
}

// A fake "no internet" error.
final noInternet = DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.connectionError,
);

void main() {
  // Frame 1: spinner.
  testWidgets('shows a spinner while loading', (tester) async {
    await pumpLoader(
      tester,
      FakeApodService([
        [sampleImageApod],
      ]),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  // Frame 2: data arrived, so the APOD replaces the spinner.
  testWidgets('shows the APOD when loading succeeds', (tester) async {
    await pumpLoader(
      tester,
      FakeApodService([
        [sampleImageApod],
      ]),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(sampleImageApod.title), findsOneWidget);
  });

  // No internet: error message + Retry button.
  testWidgets('shows an error and Retry when there is no internet', (
    tester,
  ) async {
    await pumpLoader(tester, FakeApodService([noInternet]));
    await tester.pump();

    expect(find.textContaining("Couldn't reach NASA"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  // Retry: error -> APOD, with a 2nd call to the service.
  testWidgets('Retry loads again and shows the APOD', (tester) async {
    final service = FakeApodService([
      noInternet, // call 1 fails
      [sampleImageApod], // call 2 succeeds
    ]);
    await pumpLoader(tester, service);
    await tester.pump(); // error screen

    await tester.tap(find.text('Retry'));
    await tester.pump(); // fake answers instantly -> APOD

    expect(find.text(sampleImageApod.title), findsOneWidget);
    expect(service.calls, 2); // Retry called the service again
  });

  // Empty: NASA answered with no entries -> a calm message, no crash.
  testWidgets('shows a message when the feed is empty', (tester) async {
    await pumpLoader(tester, FakeApodService([<Apod>[]])); // fake returns []
    await tester.pump();

    expect(find.textContaining('No pictures to show'), findsOneWidget);
  });
}
