import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/apod_screen.dart';
import 'package:nasa_explorer/apod_service.dart';

Future<void> main() async {
  final apods = await ApodService(Dio()).fetchRecent();
  runApp(MyApp(apod: apods.first));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.apod});

  final Apod apod;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NASA Explorer',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: ApodScreen(apod: apod),
    );
  }
}
