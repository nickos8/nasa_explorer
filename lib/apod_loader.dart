import 'package:dio/dio.dart'; // DioException
import 'package:material_ui/material_ui.dart'; // widgets
import 'package:nasa_explorer/apod.dart'; // Apod type
import 'package:nasa_explorer/apod_screen.dart'; // success screen
import 'package:nasa_explorer/apod_service.dart'; // downloader

// Loads APODs and shows one state: loading, error + Retry, empty, or success.
class ApodLoader extends StatefulWidget {
  // Service comes from outside: real in the app, fake in tests.
  const ApodLoader({super.key, required this.service});

  final ApodService service;

  @override
  State<ApodLoader> createState() => _ApodLoaderState();
}

class _ApodLoaderState extends State<ApodLoader> {
  // ── State: decides what build() shows ──
  bool _loading = true; // starts true → first frame = spinner
  String? _error; // null = no error; text = message to show
  List<Apod> _apods = const []; // loaded APODs (newest first)

  // Runs once when the screen opens. No setState allowed here.
  @override
  void initState() {
    super.initState();
    _load();
  }

  // Fetch APODs, then switch to success/empty or error.
  Future<void> _load() async {
    try {
      final apods = await widget.service.fetchRecent();
      if (!mounted) return; // screen closed while waiting → stop
      setState(() {
        _apods = apods; // may be empty; build() handles that
        _loading = false;
      });
    } on DioException catch (e) {
      // Network problem (no internet, timeout...).
      if (!mounted) return;
      setState(() {
        _error = _messageFor(e);
        _loading = false;
      });
    } catch (_) {
      // Any other problem (e.g. bad data in fromJson).
      if (!mounted) return;
      setState(() {
        _error = "Something went wrong while loading today's picture.";
        _loading = false;
      });
    }
  }

  // Retry: clear the error, show the spinner, load again.
  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _load();
  }

  // Network error type → friendly message.
  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError: // no internet
      case DioExceptionType.connectionTimeout: // too slow to connect
      case DioExceptionType.sendTimeout: // too slow to send
      case DioExceptionType.receiveTimeout: // too slow to answer
        return "Couldn't reach NASA. Check your internet connection.";
      default:
        return "Something went wrong while loading today's picture.";
    }
  }

  // Pick the screen for the current state.
  // Order matters: loading → error → empty → success (.first needs items).
  @override
  Widget build(BuildContext context) {
    // ⏳ Loading
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // ⚠️ Error: message + Retry
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Astronomy Picture of the Day')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min, // shrink to fit
              children: [
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16), // gap
                FilledButton(onPressed: _retry, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      );
    }

    // 📭 Empty: NASA answered, but with no entries.
    if (_apods.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Astronomy Picture of the Day')),
        body: const Center(child: Text('No pictures to show right now.')),
      );
    }

    // 🌌 Success: newest APOD.
    return ApodScreen(apod: _apods.first);
  }
}
