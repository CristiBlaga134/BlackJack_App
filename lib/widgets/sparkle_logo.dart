import 'package:flutter/material.dart';

class SparkleLogo extends StatefulWidget {
  const SparkleLogo({super.key});

  @override
  State<SparkleLogo> createState() => _SparkleLogoState();
}

class _SparkleLogoState extends State<SparkleLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(); // loop forever
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // helper for a triangle-wave style opacity (0 → 1 → 0)
  double _pulse(double t, double offset) {
    final v = (t + offset) % 1.0;
    return v < 0.5 ? v * 2 : (1 - v) * 2;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final logoWidth = constraints.maxWidth * 0.5;

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final t = _controller.value;

            final o1 = _pulse(t, 0.0);
            final o2 = _pulse(t, 0.33);
            final o3 = _pulse(t, 0.66);

            return Stack(
              alignment: Alignment.center,
              children: [
                // LOGO
                SizedBox(
                  width: logoWidth,
                  child: Image.asset(
                    'assets/blackjack_logo.png',
                    fit: BoxFit.contain,
                  ),
                ),

                // Sparkle top-left
                Positioned(
                  top: 10,
                  left: 40,
                  child: Transform.scale(
                    scale: 0.8 + 0.4 * o1,
                    child: _sparkle(opacity: o1),
                  ),
                ),

                // Sparkle top-right
                Positioned(
                  top: 0,
                  right: 50,
                  child: Transform.scale(
                    scale: 0.7 + 0.5 * o2,
                    child: _sparkle(opacity: o2),
                  ),
                ),

                // Sparkle bottom-right
                Positioned(
                  bottom: 10,
                  right: 30,
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * o3,
                    child: _sparkle(opacity: o3),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _sparkle({required double opacity}) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.9),
          boxShadow: [
            BoxShadow(
              color: Colors.yellow.withOpacity(0.7),
              blurRadius: 10,
              spreadRadius: 3,
            ),
          ],
        ),
      ),
    );
  }
}
