import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasa_explorer/apod_service.dart';

void main() {
  test('fetchRecent turns the feed into Apods', () async {
    // 1. Load the saved NASA data (the fixture from Task 1).
    final feed = jsonDecode(
      File('test/fixtures/apod_feed_sample.json').readAsStringSync(),
    ) as List<dynamic>;

    // 2. Make a Dio whose interceptor answers EVERY request with the fixture,
    //    so the request never reaches the internet.
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(requestOptions: options, data: feed, statusCode: 200),
          );
        },
      ),
    );

    // 3. Give that Dio to the service and ask for the APODs.
    final apods = await ApodService(dio).fetchRecent();

    // 4. Same number of Apods as entries in the fixture,
    //    and the first one has the fixture's first date.
    expect(apods, hasLength(feed.length));
    expect(apods.first.date, (feed.first as Map<String, dynamic>)['date']);
  });
}
