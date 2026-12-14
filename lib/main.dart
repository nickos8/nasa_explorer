import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod_screen.dart';
import 'package:nasa_explorer/sample_apods.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NASA Explorer',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: ApodScreen(apod: sampleImageApod),
    );
  }
}
