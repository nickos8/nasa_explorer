import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/feed_bloc.dart';
import 'package:nasa_explorer/feed_event.dart';
import 'package:nasa_explorer/feed_state.dart';
import 'package:nasa_explorer/sample_apods.dart';

import 'fakes/fake_apod_service.dart';

// A fake "no internet" error.
final noInternet = DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.connectionError,
);

void main() {
  // The Bloc starts in Loading, so the first frame shows the spinner.
  test('starts in FeedLoading', () {
    final bloc = FeedBloc(FakeApodService([[sampleImageApod]]));
    expect(bloc.state, isA<FeedLoading>());
    bloc.close();
  });

  // Items -> Loading, then Success (carrying 1 APOD).
  blocTest<FeedBloc, FeedState>(
    'FeedRequested with items emits FeedLoading then FeedSuccess',
    build: () => FeedBloc(FakeApodService([[sampleImageApod]])),
    act: (bloc) => bloc.add(const FeedRequested()),
    expect: () => [
      isA<FeedLoading>(), // the first emit always goes out
      isA<FeedSuccess>().having((s) => s.apods.length, 'apods.length', 1),
    ],
  );

  // Empty list -> Loading, then Empty.
  blocTest<FeedBloc, FeedState>(
    'FeedRequested with an empty list emits FeedLoading then FeedEmpty',
    build: () => FeedBloc(FakeApodService([<Apod>[]])),
    act: (bloc) => bloc.add(const FeedRequested()),
    expect: () => [isA<FeedLoading>(), isA<FeedEmpty>()],
  );

  // No internet -> Loading, then Error with the friendly message.
  blocTest<FeedBloc, FeedState>(
    'FeedRequested without internet emits FeedLoading then FeedError',
    build: () => FeedBloc(FakeApodService([noInternet])),
    act: (bloc) => bloc.add(const FeedRequested()),
    expect: () => [
      isA<FeedLoading>(),
      isA<FeedError>().having(
        (s) => s.message,
        'message',
        contains("Couldn't reach NASA"),
      ),
    ],
  );

  // Retry from an error -> Loading, then Success.
  blocTest<FeedBloc, FeedState>(
    'FeedRetried after an error emits FeedLoading then FeedSuccess',
    build: () => FeedBloc(FakeApodService([[sampleImageApod]])),
    seed: () => const FeedError('No internet'), // start as if it had failed
    act: (bloc) => bloc.add(const FeedRetried()),
    expect: () => [isA<FeedLoading>(), isA<FeedSuccess>()],
  );
}