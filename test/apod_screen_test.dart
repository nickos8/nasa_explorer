import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/apod_screen.dart';
import 'package:nasa_explorer/sample_apods.dart';

void main() {
  testWidgets('shows title, date, credit and explanation', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ApodScreen(apod: sampleImageApod)),
    );

    expect(
      find.text('Carina Nebula Complex from Roman Space Telescope'),
      findsOneWidget,
    );
    expect(find.text('2026-12-08'), findsOneWidget);
    expect(find.text('NASA, STScI, Caltech/IPAC'), findsOneWidget);
    expect(find.textContaining('How do stars form and die?'), findsOneWidget);
  });

  testWidgets('picture that fails to load shows a fallback', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ApodScreen(apod: sampleImageApod)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Picture could not be loaded'), findsOneWidget);
  });

  testWidgets('video entry shows a notice and no picture', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ApodScreen(apod: sampleVideoApod)),
    );

    expect(
      find.text('This entry is a video. Videos are not supported yet.'),
      findsOneWidget,
    );
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('entry without credit does not show null', (tester) async {
    const apod = Apod(
      date: '2026-12-10',
      title: 'T',
      explanation: 'E',
      mediaType: 'video',
    );
    await tester.pumpWidget(const MaterialApp(home: ApodScreen(apod: apod)));

    expect(find.textContaining('null'), findsNothing);
  });

  testWidgets('long explanation scrolls instead of overflowing', (
    tester,
  ) async {
    final apod = Apod(
      date: '2026-12-10',
      title: 'T',
      explanation: 'Long text. ' * 400,
      mediaType: 'video',
    );
    await tester.pumpWidget(MaterialApp(home: ApodScreen(apod: apod)));

    expect(tester.takeException(), isNull);
  });

  testWidgets('explanation starts short, Read more expands it', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ApodScreen(apod: sampleImageApod)),
    );
    Text explanation() =>
        tester.widget<Text>(find.byKey(const Key('apod-explanation')));

    expect(explanation().maxLines, 4);

    await tester.tap(find.text('Read more'));
    await tester.pump();

    expect(explanation().maxLines, isNull);
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('Show less returns to the short view', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ApodScreen(apod: sampleImageApod)),
    );

    await tester.tap(find.text('Read more'));
    await tester.pump();
    await tester.tap(find.text('Show less'));
    await tester.pump();

    expect(find.text('Read more'), findsOneWidget);
  });
}
