import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/iptv_models.dart';

class XtreamService {
  final http.Client client;
  XtreamService({http.Client? client}) : client = client ?? http.Client();

  Uri _uri(String base, String path, [Map<String, String> query = const {}]) {
    final normalized = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return Uri.parse('$normalized/$path').replace(queryParameters: query);
  }

  Future<dynamic> _get(String base, String user, String pass, String action, [Map<String, String> extra = const {}]) async {
    final query = {'username': user, 'password': pass, 'action': action, ...extra};
    final response = await client.get(_uri(base, 'player_api.php', query));
    if (response.statusCode < 200 || response.statusCode >= 300) throw Exception('Serveur IPTV HTTP ${response.statusCode}');
    return jsonDecode(response.body);
  }

  Future<List<Map<String, dynamic>>> categories(PlaylistProfile p, String type) async => List<Map<String, dynamic>>.from(await _get(p.serverUrl, p.username, p.password, 'get_${type}_categories'));

  Future<List<MediaItem>> live(PlaylistProfile p, {String? categoryId}) async {
    final value = await _get(p.serverUrl, p.username, p.password, 'get_live_streams', categoryId == null ? const {} : {'category_id': categoryId});
    return _mapStreams(List<Map<String, dynamic>>.from(value), p, MediaKind.live);
  }

  Future<List<MediaItem>> vod(PlaylistProfile p, {String? categoryId}) async {
    final value = await _get(p.serverUrl, p.username, p.password, 'get_vod_streams');
    final filtered = List<Map<String, dynamic>>.from(value).where((x) => categoryId == null || '${x['category_id']}' == categoryId);
    return filtered.map((x) => MediaItem(id: '${x['stream_id']}', name: '${x['name']}', streamUrl: _streamUrl(p, '${x['stream_id']}', x['container_extension'] ?? 'mp4', 'movie'), kind: MediaKind.vod, logo: x['stream_icon'] as String?, categoryId: '${x['category_id']}', containerExtension: x['container_extension'] as String?, plot: x['plot'] as String?)).toList();
  }

  Future<List<MediaItem>> series(PlaylistProfile p) async {
    final value = await _get(p.serverUrl, p.username, p.password, 'get_series');
    return List<Map<String, dynamic>>.from(value).map((x) => MediaItem(id: '${x['series_id']}', name: '${x['name']}', streamUrl: '', kind: MediaKind.series, logo: x['cover'] as String?, categoryId: '${x['category_id']}', plot: x['plot'] as String?)).toList();
  }

  Future<Map<String, dynamic>> seriesInfo(PlaylistProfile p, String seriesId) async {
    final response = await client.get(_uri(p.serverUrl, 'player_api.php', {'username': p.username, 'password': p.password, 'action': 'get_series_info', 'series_id': seriesId}));
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<EpgProgram>> epg(PlaylistProfile p, String streamId) async {
    final value = await _get(p.serverUrl, p.username, p.password, 'get_short_epg', {'stream_id': streamId, 'limit': '20'});
    return List<Map<String, dynamic>>.from(value['epg_listings'] ?? value).map((x) => EpgProgram(title: _decode(x['title']), start: _parseDate(x['start']), end: _parseDate(x['end']), description: _decode(x['description']))).toList();
  }

  List<MediaItem> _mapStreams(List<Map<String, dynamic>> rows, PlaylistProfile p, MediaKind kind) => rows.map((x) => MediaItem(id: '${x['stream_id']}', name: '${x['name']}', streamUrl: _streamUrl(p, '${x['stream_id']}', x['container_extension'] ?? 'ts', 'live'), kind: kind, logo: x['stream_icon'] as String?, categoryId: '${x['category_id']}', containerExtension: x['container_extension'] as String?)).toList();
  String _streamUrl(PlaylistProfile p, String id, String ext, String type) => '${p.serverUrl.replaceFirst(RegExp(r'/$'), '')}/$type/${p.username}/${p.password}/$id.$ext';
  String _decode(dynamic v) {
    if (v == null) return '';
    try { return utf8.decode(base64.decode('$v'), allowMalformed: true); } catch (_) { return '$v'; }
  }
  DateTime _parseDate(dynamic v) => DateTime.tryParse('$v') ?? DateTime.now();
}
