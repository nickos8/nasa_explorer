import 'package:dio/dio.dart';
import 'package:nasa_explorer/apod.dart';
import 'package:nasa_explorer/apod_service.dart';

class FakeApodService extends ApodService {
  FakeApodService(this._results) : super(Dio());

  final List<Object> _results;

  int calls = 0;

  @override
  Future<List<Apod>> fetchRecent() async {
    final result =
        _results[calls < _results.length ? calls : _results.length - 1];

    calls++;

    if (result is List<Apod>) return result;

    throw result;
  }
}
