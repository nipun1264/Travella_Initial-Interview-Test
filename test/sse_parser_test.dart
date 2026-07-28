import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:travela_search/src/sse_parser.dart';

void main() {
  test('parses separate SSE frames progressively', () async {
    final input = Stream.fromIterable([
      utf8.encode(
          'event: meta\ndata: {"total_count":2}\n\nevent: item\ndata: {"id":1}\n\n')
    ]);
    final events = await parseSse(input).toList();
    expect(events.map((e) => e.name), ['meta', 'item']);
    expect(events.last.data['id'], 1);
  });
}
