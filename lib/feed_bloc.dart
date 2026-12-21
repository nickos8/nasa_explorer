import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nasa_explorer/apod_service.dart';
import 'package:nasa_explorer/feed_event.dart';
import 'package:nasa_explorer/feed_state.dart';

// The "kitchen manager": receives events, does the work, emits states.
// Bloc<FeedEvent, FeedState> = "takes FeedEvents in, gives FeedStates out".
class FeedBloc extends Bloc<FeedEvent, FeedState> {
  // Receives the service (real in the app, fake in tests).
  // super(const FeedLoading()) = the starting state → first frame = spinner.
  FeedBloc(this._service) : super(const FeedLoading()) {
    // "When this event arrives, run this handler." Both use the same one.
    on<FeedRequested>(_onLoad);
    on<FeedRetried>(_onLoad);
  }

  final ApodService _service;

  // Load the feed and emit the result. (This was _load() in ApodLoader.)
  Future<void> _onLoad(FeedEvent event, Emitter<FeedState> emit) async {
    emit(const FeedLoading()); // skipped if we're already loading
    try {
      final apods = await _service.fetchRecent();
      emit(apods.isEmpty ? const FeedEmpty() : FeedSuccess(apods));
    } on DioException catch (e) {
      emit(FeedError(_messageFor(e))); // network problem
    } catch (_) {
      emit(const FeedError("Something went wrong while loading today's picture."));
    }
  }

  // Network error type → friendly message. (Moved here unchanged.)
  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return "Couldn't reach NASA. Check your internet connection.";
      default:
        return "Something went wrong while loading today's picture.";
    }
  }
}