// What can HAPPEN to the feed. A closed family: only these 2 events exist.
sealed class FeedEvent {
  const FeedEvent();
}

// The screen opened: load the feed.
final class FeedRequested extends FeedEvent {
  const FeedRequested();
}

// The user tapped Retry: load again.
final class FeedRetried extends FeedEvent {
  const FeedRetried();
}