import 'dart:async';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../../core/models/iptv_models.dart';
import '../../core/state/app_state.dart';

class PlayerScreen extends StatefulWidget {
  final MediaItem item;
  final AppState state;
  const PlayerScreen({super.key, required this.item, required this.state});
  @override State<PlayerScreen> createState() => _PlayerScreenState();
}
class _PlayerScreenState extends State<PlayerScreen> {
  late final Player player;
  late final VideoController controller;
  Timer? retryTimer;
  int retries = 0;
  @override void initState() { super.initState(); player = Player(configuration: const PlayerConfiguration(muted: false)); controller = VideoController(player); _open(); }
  Future<void> _open() async { await widget.state.watch(widget.item); try { await player.open(Media(widget.item.streamUrl, httpHeaders: const {'User-Agent': 'StreamBox IPTV/1.0'})); retries = 0; } catch (_) { _retry(); } }
  void _retry() { if (retries >= 5) return; retries++; retryTimer?.cancel(); retryTimer = Timer(Duration(seconds: retries * 2), _open); }
  @override void dispose() { retryTimer?.cancel(); player.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(backgroundColor: Colors.black, appBar: AppBar(title: Text(widget.item.name)), body: Shortcuts(shortcuts: const {SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(TraversalDirection.up), SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(TraversalDirection.down)}, child: Stack(children: [Center(child: Video(controller: controller, controls: AdaptiveVideoControls)), Positioned(left: 16, right: 16, bottom: 20, child: SafeArea(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [IconButton(onPressed: () => player.seek(player.state.position - const Duration(seconds: 10)), icon: const Icon(Icons.replay_10, color: Colors.white)), StreamBuilder<Duration>(stream: player.stream.position, builder: (_, snap) => Text('${snap.data ?? Duration.zero}', style: const TextStyle(color: Colors.white))), IconButton(onPressed: () => player.seek(player.state.position + const Duration(seconds: 10)), icon: const Icon(Icons.forward_10, color: Colors.white))]))) ]));
}
