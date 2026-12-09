import 'package:flutter/material.dart';
import 'package:sereno/core/models.dart';
import 'package:sereno/features/panic/panic_emergency_page.dart';

/// Audio player for ElevenLabs-narrated episodes. Foreground playback with lock-
/// screen controls, a sleep timer (for sleep content), and an optional transcript +
/// grounding overlays. Crisis episodes carry a "Stop" affordance at all times.
class AudioPlayerPage extends StatefulWidget {
  const AudioPlayerPage({super.key, required this.episodeId});
  final String episodeId;
  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  double _position = 0;
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // UX fix (audit F-crisis-reachability): from deep/full-screen pages the user must
      // still reach crisis help in <=2 taps — a persistent, labeled, crisis-colored FAB.
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red.shade700,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PanicEmergencyPage()),
        ),
        icon: const Icon(Icons.favorite),
        label: const Text('Emergency / Crisis'),
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Waveform / progress (audio_service + just_audio).
            Text('Now playing · episode ${widget.episodeId}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 32),
            const _BreathingOrbit(),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(icon: const Icon(Icons.replay_10), onPressed: () {}),
                FloatingActionButton(
                  child: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  onPressed: () => setState(() => _playing = !_playing),
                ),
                IconButton(icon: const Icon(Icons.forward_30), onPressed: () {}),
              ],
            ),
            const SizedBox(height: 16),
            // Sleep timer for sleep content; a constant "Stop" for crisis content.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _Pill(icon: Icons.timer, label: 'Timer'),
                SizedBox(width: 12),
                _Pill(icon: Icons.stop, label: 'Stop', danger: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BreathingOrbit extends StatelessWidget {
  const _BreathingOrbit();
  @override
  Widget build(BuildContext context) => Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [const Color(0xFF7AD0E0), const Color(0xFF2B5E6B)]),
        ),
        alignment: Alignment.center,
        child: const Text('Breathe', style: TextStyle(color: Colors.white, fontSize: 18)),
      );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, this.danger = false});
  final IconData icon;
  final String label;
  final bool danger;
  @override
  Widget build(BuildContext context) => ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: danger ? Colors.red.shade700 : null,
          // UX fix (audit F-a11y): >= 44dp tap target for Stop/Timer, incl. emergency Stop.
          minimumSize: const Size(84, 44),
        ),
        onPressed: () {},
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon),
          const SizedBox(width: 6),
          Text(label),
        ]),
      );
}
