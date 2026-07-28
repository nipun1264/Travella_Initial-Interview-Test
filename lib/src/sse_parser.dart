import 'dart:async';
import 'dart:convert';

class SseEvent {
  const SseEvent(this.name, this.data);
  final String name;
  final Map<String, dynamic> data;
}

/// Converts SSE lines into frames without waiting for the HTTP response to end.
Stream<SseEvent> parseSse(Stream<List<int>> bytes) async* {
  var eventName = 'message';
  final data = <String>[];
  await for (final line
      in utf8.decoder.bind(bytes).transform(const LineSplitter())) {
    if (line.isEmpty) {
      if (data.isNotEmpty) {
        yield SseEvent(
            eventName, jsonDecode(data.join('\n')) as Map<String, dynamic>);
      }
      eventName = 'message';
      data.clear();
    } else if (line.startsWith('event:')) {
      eventName = line.substring(6).trim();
    } else if (line.startsWith('data:')) {
      data.add(line.substring(5).trimLeft());
    }
  }
  if (data.isNotEmpty) {
    yield SseEvent(
        eventName, jsonDecode(data.join('\n')) as Map<String, dynamic>);
  }
}
