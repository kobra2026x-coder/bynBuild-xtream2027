import 'package:flutter/foundation.dart';
import '../models/iptv_models.dart';
import '../services/storage_service.dart';
import '../services/xtream_service.dart';
import '../services/m3u_parser.dart';

class AppState extends ChangeNotifier {
  final StorageService storage;
  final XtreamService xtream;
  AppState({StorageService? storage, XtreamService? xtream}) : storage = storage ?? StorageService(), xtream = xtream ?? XtreamService();

  List<PlaylistProfile> profiles = [];
  PlaylistProfile? activeProfile;
  List<MediaItem> live = [], movies = [], series = [];
  Set<String> favorites = {};
  MediaItem? lastWatched;
  bool loading = false;
  String? error;

  Future<void> init() async { profiles = await storage.loadProfiles(); favorites = await storage.loadFavorites(); lastWatched = await storage.loadLastWatched(); if (profiles.isNotEmpty) await selectProfile(profiles.first); notifyListeners(); }
  Future<void> selectProfile(PlaylistProfile p) async { activeProfile = p; loading = true; error = null; notifyListeners(); try { if (p.kind == PlaylistKind.xtream) { live = await xtream.live(p); movies = await xtream.vod(p); series = await xtream.series(p); } else if (p.playlistContent != null) { live = await parseM3uInIsolate(p.playlistContent!); } else if (p.sourceUrl != null) { live = await parseM3uFromUrl(p.sourceUrl!); } } catch (e) { error = e.toString(); } finally { loading = false; notifyListeners(); } }
  Future<void> importM3u(String name, String content, {String? sourceUrl}) async { final items = await parseM3uInIsolate(content); final p = PlaylistProfile(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name, kind: PlaylistKind.m3u, sourceUrl: sourceUrl, playlistContent: sourceUrl == null ? content : null); profiles.add(p); activeProfile = p; live = items; await storage.saveProfiles(profiles); notifyListeners(); }
  Future<void> importM3uFromUrl(String url) async { final items = await parseM3uFromUrl(url); final p = PlaylistProfile(id: DateTime.now().microsecondsSinceEpoch.toString(), name: Uri.parse(url).host, kind: PlaylistKind.m3u, sourceUrl: url); profiles.add(p); activeProfile = p; live = items; await storage.saveProfiles(profiles); notifyListeners(); }
  Future<void> addXtream(PlaylistProfile p) async { profiles.add(p); await storage.saveProfiles(profiles); await selectProfile(p); }
  Future<void> deleteProfile(PlaylistProfile p) async { profiles.removeWhere((x) => x.id == p.id); if (activeProfile?.id == p.id) activeProfile = profiles.isEmpty ? null : profiles.first; await storage.saveProfiles(profiles); notifyListeners(); }
  bool isFavorite(MediaItem x) => favorites.contains('${activeProfile?.id}:${x.id}');
  Future<void> toggleFavorite(MediaItem x) async { final key = '${activeProfile?.id}:${x.id}'; isFavorite(x) ? favorites.remove(key) : favorites.add(key); await storage.saveFavorites(favorites); notifyListeners(); }
  Future<void> watch(MediaItem x) async { lastWatched = x; await storage.saveLastWatched(x); notifyListeners(); }
}
