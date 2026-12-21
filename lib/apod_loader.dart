import 'package:flutter_bloc/flutter_bloc.dart'; // BlocProvider, BlocBuilder
import 'package:material_ui/material_ui.dart'; // widgets (same as before)
import 'package:nasa_explorer/apod_screen.dart'; // success screen
import 'package:nasa_explorer/apod_service.dart'; // downloader
import 'package:nasa_explorer/feed_bloc.dart'; // the brain
import 'package:nasa_explorer/feed_event.dart'; // FeedRequested, FeedRetried
import 'package:nasa_explorer/feed_state.dart'; // the 4 states

// Shows one screen per FeedState. No logic here: the Bloc does the work.
class ApodLoader extends StatelessWidget {
  // Service comes from outside: real in the app, fake in tests.
  const ApodLoader({super.key, required this.service});

  final ApodService service;

  @override
  Widget build(BuildContext context) {
    // Create the Bloc, start loading at once. Closed automatically later.
    return BlocProvider(
      create: (_) => FeedBloc(service)..add(const FeedRequested()),
      // Redraw whenever the state changes.
      child: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          // sealed → Dart checks that all 4 states are handled.
          return switch (state) {
            // ⏳ Loading
            FeedLoading() => const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            // ⚠️ Error: message + Retry
            FeedError(:final message) => _ErrorView(
                message: message,
                // read = grab the Bloc once, just to send an event
                onRetry: () =>
                    context.read<FeedBloc>().add(const FeedRetried()),
              ),
            // 📭 Empty
            FeedEmpty() => const _EmptyView(),
            // 🌌 Success: newest APOD
            FeedSuccess(:final apods) => ApodScreen(apod: apods.first),
          };
        },
      ),
    );
  }
}

// Error screen: message + Retry button.
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry; // what Retry does

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Astronomy Picture of the Day')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min, // shrink to fit
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16), // gap
              FilledButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ),
        ),
      ),
    );
  }
}

// Empty screen: NASA answered, but with nothing.
class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Astronomy Picture of the Day')),
      body: const Center(child: Text('No pictures to show right now.')),
    );
  }
}