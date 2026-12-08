import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/iptv_models.dart';

Future<List<MediaItem>> parseM3uInIsolate(String content) => compute(_parseM3u, content);

Future<List<MediaItem>> parseM3uFromUrl(String url) async {
  final response = await http.get(Uri.parse(url));
  if (response.statusCode < 200 || response.statusCode >= 300) throw Exception('Playlist HTTP ${response.statusCode}');
  return parseM3uInIsolate(response.body);
}

List<MediaItem> _parseM3u(String content) {
  final lines = content.split(RegExp(r'\r?\n'));
  final items = <MediaItem>[];
  Map<String, String> attrs = {};
  String name = '';
  String? logo;
  String? group;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.startsWith('#EXTINF')) {
      final comma = line.indexOf(',');
      final head = comma >= 0 ? line.substring(0, comma) : line;
      name = comma >= 0 ? line.substring(comma + 1).trim() : 'Unnamed channel';
      attrs = {};
      for (final match in RegExp(r'''([\w-]+)="([^"]*)"''').allMatches(head)) {
        attrs[match.group(1)!] = match.group(2)!;
      }
      logo = attrs['tvg-logo'];
      group = attrs['group-title'];
    } else if (line.isNotEmpty && !line.startsWith('#') && name.isNotEmpty) {
      items.add(MediaItem(id: attrs['tvg-id'] ?? '${items.length}', name: name, streamUrl: line, kind: MediaKind.live, logo: logo, group: group));
      name = '';
      logo = null;
      group = null;
    }
  }
  return items;
}
