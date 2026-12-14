import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod.dart';

class ApodScreen extends StatefulWidget {
  const ApodScreen({super.key, required this.apod});
  final Apod apod;

  @override
  State<ApodScreen> createState() => _ApodScreenState();
}

class _ApodScreenState extends State<ApodScreen> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final credit = widget.apod.credit;
    final imageUrl = widget.apod.imageUrl;
    return Scaffold(
      appBar: AppBar(title: const Text('Astronomy Picture of the Day')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (widget.apod.mediaType == 'image' && imageUrl != null)
                Image.network(
                  imageUrl,
                  errorBuilder: (context, error, stackTrace) =>
                      const Text('Picture could not be loaded'),
                )
              else
                const Text(
                  'This entry is a video. Videos are not supported yet.',
                ),
              Text(widget.apod.title),
              Text(widget.apod.date),
              if (credit != null) Text(credit),
              Text(
                widget.apod.explanation,
                key: const Key('apod-explanation'),
                maxLines: _expanded ? null : 4,
                overflow: _expanded ? null : TextOverflow.ellipsis,
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _expanded = !_expanded;
                  });
                },
                child: Text(_expanded ? 'Show less' : 'Read more'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
