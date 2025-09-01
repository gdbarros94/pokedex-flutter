import 'package:flutter/material.dart';

class PokedexFrame extends StatelessWidget {
  final Widget child;
  final bool loading;
  const PokedexFrame({super.key, required this.child, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFCC0000),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black, width: 6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
  child: Stack(
        children: [
          // Top bar with colored circles
      Positioned(
            top: 12,
            left: 24,
            right: 24,
            child: Row(
              children: [
        _animatedCircle(Colors.blue, 24, loading, delayMs: 0),
                const SizedBox(width: 8),
        _animatedCircle(Colors.red, 16, loading, delayMs: 150),
                const SizedBox(width: 8),
        _animatedCircle(Colors.yellow, 16, loading, delayMs: 300),
                const Spacer(),
        _animatedCircle(Colors.green, 16, loading, delayMs: 450),
              ],
            ),
          ),
          // Main content
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _circle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }

  Widget _animatedCircle(Color color, double size, bool loading, {int delayMs = 0}) {
    if (!loading) return _circle(color, size);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      onEnd: () {},
      builder: (context, value, child) {
        return Opacity(
          opacity: 0.5 + 0.5 * (value),
          child: _circle(color, size),
        );
      },
    );
  }
}
