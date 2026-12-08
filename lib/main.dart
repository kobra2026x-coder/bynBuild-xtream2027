import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'core/state/app_state.dart';
import 'ui/screens/home_screen.dart';

Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); MediaKit.ensureInitialized(); final state = AppState(); await state.init(); runApp(StreamBoxApp(state: state)); }
class StreamBoxApp extends StatelessWidget { final AppState state; const StreamBoxApp({super.key, required this.state}); @override Widget build(BuildContext context) => MaterialApp(title: 'StreamBox IPTV', debugShowCheckedModeBanner: false, theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark), useMaterial3: true, inputDecorationTheme: const InputDecorationTheme(filled: true)), locale: const Locale('fr'), home: HomeScreen(state: state)); }
