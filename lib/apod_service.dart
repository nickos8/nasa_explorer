import 'package:dio/dio.dart';
import 'package:nasa_explorer/apod.dart';

// Downloads NASA's APOD feed and turns it into a list of clean Apods.
class ApodService {
  // The service RECEIVES its Dio (the delivery rider) from outside.
  // WHY: the real app gives a normal Dio that goes to NASA;
  // the test gives a Dio with an interceptor that answers with the fixture.
  ApodService(this._dio);

  // `_` = private to this file. Only ApodService uses it.
  final Dio _dio;

  // NASA's feed address. `static const` = one fixed value for the whole class.
  static const feedUrl = 'https://science.nasa.gov/wp-json/wp/v2/apod-basic';

  // Get the recent APODs (about 25, newest first).
  // `Future` + `async` because downloading takes time.
  Future<List<Apod>> fetchRecent() async {
    // 1. Send the GET request and WAIT for the answer.
    final response = await _dio.get(feedUrl);

    // 2. Dio already turned the JSON into Dart data.
    //    NASA's feed is a list, so promise it's a List.
    final entries = response.data as List<dynamic>;

    // 3. Turn each raw entry into a clean Apod with fromJson (Task 3).
    return entries
        .map((entry) => Apod.fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
