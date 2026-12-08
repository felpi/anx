import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// Box breathing 4-4-4-4 (in-hold-out-hold) with a calm expanding/contracting guide.
/// Used both standalone and inside the emergency panic flow.
class BoxBreathing extends StatefulWidget {
  const BoxBreathing({super.key});
  @override
  State<BoxBreathing> createState() => _BoxBreathingState();
}

class _BoxBreathingState extends State<BoxBreathing> with SingleTickerProviderStateMixin {
  static const _phases = [
    'Breathe in / Inhala',
    'Hold / Sostén',
    'Breathe out / Exhala',
    'Hold / Sostén',
  ];
  int _phase = 0;
  double _count = 0;
  late AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  StreamSubscription? _ticker;

  @override
  void initState() {
    super.initState();
    _c.repeat();
    // Advance phase every 4s to match each box side.
    _ticker = Stream.periodic(const Duration(seconds: 4)).listen((_) {
      if (!mounted) return;
      setState(() {
        _phase = (_phase + 1) % _phases.length;
        _count = 0;
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1B24),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_phases[_phase],
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600)),
              const SizedBox(height: 32),
              AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final scale = 0.5 + 0.5 * (sin(_c.value * 2 * pi) / 2 + 0.5);
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [Color(0xFF4FC3D7), Color(0xFF1B4A5A)]),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 48),
              const Text('Tap anywhere to finish / Toca para terminar',
                  style: TextStyle(color: Colors.white54)),
            ],
          ),
        ),
      ),
    );
  }
}

class Grounding54321 extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                '5-4-3-2-1 grounding / Enraízate en 5-4-3-2-1\n'
                "Notice 5 things you can see, 4 you can touch, 3 you can hear, "
                "2 you can smell, 1 you can taste.",
                style: TextStyle(fontSize: 18, height: 1.4),
              ),
            ),
          ],
        ),
      );
}
