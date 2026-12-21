import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nasa_explorer/apod_loader.dart';
import 'package:nasa_explorer/apod_service.dart';

// Starts the app at once. ApodLoader does the loading.
void main() {
  // Dio with time limits: give up instead of waiting forever.
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10), // max wait to connect
      receiveTimeout: const Duration(seconds: 20), // max wait for the answer
    ),
  );

  runApp(MyApp(service: ApodService(dio)));
}

class MyApp extends StatelessWidget {
  // Receives the service: real in the app, fake in tests.
  const MyApp({super.key, required this.service});

  final ApodService service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NASA Explorer',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: ApodLoader(service: service), // loader shows ⏳ / 🌌 / ⚠️ / 📭
    );
  }
}
