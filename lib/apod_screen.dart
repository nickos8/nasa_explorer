import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod.dart';

class ApodScreen extends StatelessWidget {
  const ApodScreen({super.key, required this.apod});
  final Apod apod;

  @override
  Widget build(BuildContext context) {
    final credit = apod.credit;
    final imageUrl = apod.imageUrl;
    return Scaffold(
      appBar: AppBar(title: const Text('NASA Explorer')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (apod.mediaType == 'image' && imageUrl != null)
                Image.network(
                  imageUrl,
                  errorBuilder: (context, error, stackTrace) =>
                      const Text('Picture could not be loaded'),
                )
              else
                const Text(
                  'This entry is a video. Videos are not supported yet.',
                ),
              Text(apod.title),
              Text(apod.date),
              if (credit != null) Text(credit),
              Text(apod.explanation),
            ],
          ),
        ),
      ),
    );
  }
}
