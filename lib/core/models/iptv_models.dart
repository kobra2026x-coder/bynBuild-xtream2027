enum PlaylistKind { xtream, m3u }

enum MediaKind { live, vod, series, episode }

class PlaylistProfile {
  final String id;
  String name;
  PlaylistKind kind;
  String serverUrl;
  String username;
  String password;
  String? sourceUrl;
  String? playlistContent;

  PlaylistProfile({required this.id, required this.name, required this.kind, this.serverUrl = '', this.username = '', this.password = '', this.sourceUrl, this.playlistContent});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'kind': kind.name, 'serverUrl': serverUrl, 'username': username, 'password': password, 'sourceUrl': sourceUrl, 'playlistContent': playlistContent};
  factory PlaylistProfile.fromJson(Map<String, dynamic> json) => PlaylistProfile(id: json['id'] as String, name: json['name'] as String, kind: PlaylistKind.values.byName(json['kind'] as String), serverUrl: json['serverUrl'] as String? ?? '', username: json['username'] as String? ?? '', password: json['password'] as String? ?? '', sourceUrl: json['sourceUrl'] as String?, playlistContent: json['playlistContent'] as String?);
}

class MediaItem {
  final String id;
  final String name;
  final String streamUrl;
  final String? logo;
  final String? group;
  final String? categoryId;
  final MediaKind kind;
  final String? containerExtension;
  final String? seriesId;
  final String? seasonNumber;
  final String? episodeNumber;
  final String? plot;

  const MediaItem({required this.id, required this.name, required this.streamUrl, required this.kind, this.logo, this.group, this.categoryId, this.containerExtension, this.seriesId, this.seasonNumber, this.episodeNumber, this.plot});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'streamUrl': streamUrl, 'logo': logo, 'group': group, 'categoryId': categoryId, 'kind': kind.name, 'containerExtension': containerExtension, 'seriesId': seriesId, 'seasonNumber': seasonNumber, 'episodeNumber': episodeNumber, 'plot': plot};
  factory MediaItem.fromJson(Map<String, dynamic> json) => MediaItem(id: '${json['id']}', name: json['name'] as String, streamUrl: json['streamUrl'] as String, kind: MediaKind.values.byName(json['kind'] as String), logo: json['logo'] as String?, group: json['group'] as String?, categoryId: json['categoryId'] as String?, containerExtension: json['containerExtension'] as String?, seriesId: json['seriesId'] as String?, seasonNumber: json['seasonNumber'] as String?, episodeNumber: json['episodeNumber'] as String?, plot: json['plot'] as String?);
}

class EpgProgram {
  final String title;
  final DateTime start;
  final DateTime end;
  final String? description;
  const EpgProgram({required this.title, required this.start, required this.end, this.description});
  bool get isLive => DateTime.now().isAfter(start) && DateTime.now().isBefore(end);
}
