import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/iptv_models.dart';

class StorageService {
  static const _profiles = 'profiles';
  static const _favorites = 'favorites';
  static const _lastWatched = 'last_watched';

  Future<List<PlaylistProfile>> loadProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_profiles) ?? []).map((x) => PlaylistProfile.fromJson(jsonDecode(x))).toList();
  }
  Future<void> saveProfiles(List<PlaylistProfile> profiles) async { final prefs = await SharedPreferences.getInstance(); await prefs.setStringList(_profiles, profiles.map((p) => jsonEncode(p.toJson())).toList()); }
  Future<Set<String>> loadFavorites() async { final prefs = await SharedPreferences.getInstance(); return (prefs.getStringList(_favorites) ?? []).toSet(); }
  Future<void> saveFavorites(Set<String> ids) async { final prefs = await SharedPreferences.getInstance(); await prefs.setStringList(_favorites, ids.toList()); }
  Future<void> saveLastWatched(MediaItem item) async { final prefs = await SharedPreferences.getInstance(); await prefs.setString(_lastWatched, jsonEncode(item.toJson())); }
  Future<MediaItem?> loadLastWatched() async { final prefs = await SharedPreferences.getInstance(); final value = prefs.getString(_lastWatched); return value == null ? null : MediaItem.fromJson(jsonDecode(value)); }
}
