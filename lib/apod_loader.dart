import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/apod_screen.dart';
import 'package:nasa_explorer/apod_service.dart';

// The screen that LOADS the APODs, then shows the right thing:
// a spinner while waiting, then the APOD (Task 2).
// Error, Retry and empty come in Tasks 3 and 4.
class ApodLoader extends StatefulWidget {
  // It RECEIVES the service from outside:
  //   the real app gives the real ApodService (Task 5);
  //   tests give FakeApodService.
  const ApodLoader({super.key, required this.service});

  final ApodService service;

  @override
  State<ApodLoader> createState() => _ApodLoaderState();
}

class _ApodLoaderState extends State<ApodLoader> {
  // The screen's memory. It STARTS in the loading state,
  // so the very first frame shows the spinner.
  bool _loading = true;
  List<Apod> _apods = const [];

  // Runs ONCE, when the screen first appears: the right moment to start loading.
  @override
  void initState() {
    super.initState(); // always first: let Flutter set up the State
    _load(); // start loading (we don't wait for it here)
  }

  // Ask the service for the APODs, then update the screen.
  Future<void> _load() async {
    final apods = await widget.service.fetchRecent();

    // While we waited, the user may have left this screen.
    // `mounted` = "is this screen still on display?". If not, stop:
    // calling setState on a screen that's gone causes an error.
    if (!mounted) return;

    // Save the data and stop loading, then redraw.
    setState(() {
      _apods = apods;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // STATE 1: LOADING -> a spinner in the middle of the screen.
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // STATE 2: SUCCESS -> your Stage 2 screen, with today's (first) APOD.
    return ApodScreen(apod: _apods.first);
  }
}
