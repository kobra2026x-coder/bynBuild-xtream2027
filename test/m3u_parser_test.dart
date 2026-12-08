import 'package:flutter_test/flutter_test.dart';
import 'package:streambox_iptv/core/services/m3u_parser.dart';

void main() {
  test('parse EXTINF metadata', () async {
    const input = '#EXTM3U\n#EXTINF:-1 tvg-id="news" tvg-logo="https://logo" group-title="News",News One\nhttps://example/live.m3u8';
    final items = await parseM3uInIsolate(input);
    expect(items.single.name, 'News One');
    expect(items.single.logo, 'https://logo');
    expect(items.single.group, 'News');
    expect(items.single.streamUrl, 'https://example/live.m3u8');
  });
}
