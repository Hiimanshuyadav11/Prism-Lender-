import 'package:flutter/material.dart';

import '../../../core/constants/palette.dart';

class FloatingMicButton extends StatefulWidget {
  const FloatingMicButton({super.key, required this.onTap, this.onLongPress});

  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  State<FloatingMicButton> createState() => _FloatingMicButtonState();
}

class _FloatingMicButtonState extends State<FloatingMicButton> with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1, end: 1.05).animate(
        CurvedAnimation(parent: _breath, curve: Curves.easeInOut),
      ),
      child: SizedBox(
        width: 72,
        height: 72,
        child: Material(
          color: PrismPalette.primary,
          shape: const CircleBorder(),
          elevation: 8,
          shadowColor: PrismPalette.primary.withValues(alpha: 0.5),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: const Icon(Icons.mic, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
