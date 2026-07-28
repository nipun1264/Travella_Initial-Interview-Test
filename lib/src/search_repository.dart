import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';
import 'sse_parser.dart';

class SearchRepository {
  SearchRepository({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const _base = 'https://search.travela.xyz/api';

  Future<List<Location>> locations(String query) async {
    final uri = Uri.parse('$_base/popular-locations')
        .replace(queryParameters: {'q': query});
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Could not load locations (${response.statusCode})');
    }
    final data =
        (jsonDecode(response.body) as Map<String, dynamic>)['data'] as List;
    return data
        .map((item) => Location.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Stream<SseEvent> search(Location location, SearchFilters filters) async* {
    final query = <String, String>{
      'location_id': '${location.id}',
      'location': '${location.lng}, ${location.lat}',
      'address_name': location.name,
      'from': _date(filters.from),
      'to': _date(filters.to),
      'guest': '${filters.guests}',
      'rooms': '1',
      'price': filters.price,
      'page': '1',
      'per_page': '20',
      if (location.within != null) 'within': '${location.within}',
      if (location.tier1 != null) 'tier_1': '${location.tier1}',
      if (location.tier2 != null) 'tier_2': '${location.tier2}',
    };
    final request = http.Request('GET',
        Uri.parse('$_base/search/stream').replace(queryParameters: query));
    request.headers['Accept'] = 'text/event-stream';
    final response = await _client.send(request);
    if (response.statusCode != 200) {
      throw Exception('Search failed (${response.statusCode})');
    }
    yield* parseSse(response.stream);
  }

  String _date(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  void dispose() => _client.close();
}
