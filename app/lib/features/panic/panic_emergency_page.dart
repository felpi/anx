import 'package:flutter/material.dart';
import 'package:sereno/features/player/audio_player_page.dart';
import 'package:sereno/features/panic/box_breathing.dart';

/// Emergency panic toolkit — ALWAYS reachable (1 tab tap) and NEVER paywalled.
/// "In the moment" guidance designed for someone in crisis: few words, one clear
/// next action at a time, large tap targets, calm-but-urgent visuals.
class PanicEmergencyPage extends StatelessWidget {
  const PanicEmergencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency / Emergencia'),
        leading: const Icon(Icons.favorite),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _Banner(
            text: "You're safe. Breathe with us. / Estás a salvo. Respira con nosotros.",
            onAccent: true,
          ),
          _Banner(
            text:
                "If you are in danger, call local emergency services "
                "(e.g. 112 in Spain, 911 in the US). / Si estás en peligro, "
                "llama a los servicios de emergencia locales.",
            onDanger: true,
          ),
          const SizedBox(height: 16),

          // Step 1: breathe — most immediate panic intervention.
          _BigAction(
            icon: Icons.air,
            title: 'Breathe with me (4-7-8)\nRespira conmigo',
            subtitle: 'Calm your body right now / Calma tu cuerpo ahora',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BoxBreathing()),
            ),
          ),

          // Step 2: grounding.
          _BigAction(
            icon: Icons.accessibility,
            title: 'Ground yourself 5-4-3-2-1\nEnraízate',
            subtitle: 'Notice names around you / Nombra lo que ves',
            onTap: () =>
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => Grounding54321())),
          ),

          // Step 3: listen to a calming track (free, not paywalled).
          _BigAction(
            icon: Icons.music_note,
            title: 'Calm audio / Audio calmante',
            subtitle: 'A guided track you can play now',
            onTap: () =>
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AudioPlayerPage(episodeId: 'free_panic_guide'))),
          ),

          _Banner(
            text: "Need to talk now? / ¿Necesitas hablar ahora? \n"
                "Open Crisis & Emergency for localized hotlines / Abre Crisis y Emergencias",
            onAccent: true,
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.onAccent = false, this.onDanger = false});
  final String text;
  final bool onAccent;
  final bool onDanger;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: onDanger
                ? Colors.orange.shade50
                : onAccent
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
            border: onDanger ? Border.all(color: Colors.orange, width: 2) : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              text,
              style: TextStyle(
                // UX fix (audit F-a11y): guarantee AA contrast on the light banner
                // backgrounds — dark brown on the orange50 danger banner, onPrimaryContainer
                // on the accent (primaryContainer) banner.
                color: onDanger
                    ? const Color(0xFF3E2723)
                    : Theme.of(context).colorScheme.onPrimaryContainer,
                fontSize: 16,
                fontWeight: onDanger ? FontWeight.bold : FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ),
      );
}

class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          // Large tap target (>=44dp) — a UX-audit focus item for crisis surfaces.
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, size: 34, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, height: 1.3)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      );
}
