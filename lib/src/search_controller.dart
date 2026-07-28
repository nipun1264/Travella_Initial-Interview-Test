import 'dart:async';
import 'package:flutter/foundation.dart';
import 'models.dart';
import 'search_repository.dart';
import 'sse_parser.dart';

enum SearchStatus { idle, streaming, done, empty, error }

class SearchStateController extends ChangeNotifier {
  SearchStateController(this._repository);
  final SearchRepository _repository;
  Timer? _debounce;
  StreamSubscription<SseEvent>? _subscription;
  int _requestVersion = 0;
  List<Location> suggestions = [];
  List<Stay> stays = [];
  SearchStatus status = SearchStatus.idle;
  String? error;
  int? totalCount;
  Location? selectedLocation;
  SearchFilters? lastFilters;

  void lookup(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      suggestions = [];
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        suggestions = await _repository.locations(value.trim());
      } catch (_) {
        suggestions = [];
      }
      notifyListeners();
    });
  }

  void selectLocation(Location location) {
    selectedLocation = location;
    suggestions = [];
    notifyListeners();
  }

  Future<void> search(SearchFilters filters) async {
    final location = selectedLocation;
    if (location == null) {
      error = 'Choose a location before searching.';
      status = SearchStatus.error;
      notifyListeners();
      return;
    }
    await _subscription?.cancel();
    final version = ++_requestVersion;
    stays = [];
    totalCount = null;
    error = null;
    lastFilters = filters;
    status = SearchStatus.streaming;
    notifyListeners();
    _subscription = _repository.search(location, filters).listen((event) {
      if (version != _requestVersion) return;
      if (event.name == 'meta') {
        totalCount = (event.data['total_count'] as num?)?.toInt();
      }
      if (event.name == 'item') stays = [...stays, Stay.fromJson(event.data)];
      if (event.name == 'error') {
        error = event.data['message']?.toString() ?? 'The search failed.';
        status = SearchStatus.error;
      }
      if (event.name == 'done') {
        status = stays.isEmpty ? SearchStatus.empty : SearchStatus.done;
      }
      notifyListeners();
    }, onError: (Object e) {
      if (version == _requestVersion) {
        error = e.toString();
        status = SearchStatus.error;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _requestVersion++;
    _debounce?.cancel();
    _subscription?.cancel();
    _repository.dispose();
    super.dispose();
  }
}
