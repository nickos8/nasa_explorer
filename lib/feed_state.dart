import 'package:nasa_explorer/apod.dart';

// What the feed can BE right now. A closed family: only these 4 states exist.
sealed class FeedState {
  const FeedState();
}

// Waiting for NASA → spinner.
final class FeedLoading extends FeedState {
  const FeedLoading();
}

// NASA answered with items → show them.
final class FeedSuccess extends FeedState {
  const FeedSuccess(this.apods);
  final List<Apod> apods; // the data this state carries
}

// NASA answered with nothing → "No pictures".
final class FeedEmpty extends FeedState {
  const FeedEmpty();
}

// Something failed → message + Retry.
final class FeedError extends FeedState {
  const FeedError(this.message);
  final String message; // the text to show
}