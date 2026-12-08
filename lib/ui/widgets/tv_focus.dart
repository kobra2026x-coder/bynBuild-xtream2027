import 'package:flutter/material.dart';

class TvFocusable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  const TvFocusable({super.key, required this.child, this.onPressed, this.focusNode});
  @override State<TvFocusable> createState() => _TvFocusableState();
}
class _TvFocusableState extends State<TvFocusable> {
  bool focused = false;
  @override Widget build(BuildContext context) => FocusableActionDetector(
    focusNode: widget.focusNode,
    autofocus: false,
    onFocusChange: (v) => setState(() => focused = v),
    shortcuts: const {SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(), SingleActivator(LogicalKeyboardKey.select): ActivateIntent()},
    actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) { widget.onPressed?.call(); return null; })},
    child: AnimatedScale(scale: focused ? 1.04 : 1, duration: const Duration(milliseconds: 120), child: AnimatedContainer(duration: const Duration(milliseconds: 120), decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: focused ? Theme.of(context).colorScheme.primary : Colors.transparent, width: 3)), child: widget.child)),
  );
}
