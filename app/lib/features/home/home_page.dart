import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sereno/core/models.dart';

/// Home: daily-practice prompt, "What's on your mind?" quick entry, and a
/// prominent Emergency shortcut. The "What's on your mind" selector routes users
/// to the right course (anxiety, sleep, focus, panic) — a Headspace-style on-ramp.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // UX fix (from audit F-cognitive-load): show 3-4 primary options + a "More" expander
  // instead of 6 at once, to lower decision friction in anxiety states.
  static const _primaryMoods = ['Anxious', 'Sleepless', 'Overthinking', 'Sad'];
  static const _moreMoods = ['Tired', 'Angry', 'Lonely', 'Scared', 'Nervous'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _Greeting(),
            const SizedBox(height: 16),
            _EmergencyShortcut(onTap: () => context.go('/emergency')),
            const SizedBox(height: 20),
            const Text('What\'s on your mind? / ¿Qué sientes?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ..._primaryMoods.map((m) => _MoodChip(mood: m)),
                ActionChip(label: const Text('More / Ver más'), onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: _moreMoods.map((m) => ListTile(
                          title: Text(m),
                          onTap: () => context.go('/courses?mood=${m.toLowerCase()}'),
                        )).toList(),
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Continue / Continuar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const _ContinueCard(),
          ],
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Breathe. You\'ve got this.', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Text('Take up your own space, one minute at a time.', style: TextStyle(color: Color(0xFF595959))),
        ],
      );
}

class _EmergencyShortcut extends StatelessWidget {
  const _EmergencyShortcut({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
        color: Colors.orange.shade50,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: const [
              Icon(Icons.favorite),
              SizedBox(width: 12),
              Expanded(
                child: Text('Panic or crisis? Get help now / ¿Pánico o crisis? Ayuda ahora',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
              ),
            ]),
          ),
        ),
      );
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({required this.mood});
  final String mood;
  @override
  Widget build(BuildContext context) => ActionChip(
        label: Text(mood),
        onPressed: () => context.go('/courses?mood=${mood.toLowerCase()}'),
      );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard();
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          title: const Text('Managing Anxiety — 3 min / Gestionar la ansiedad'),
          subtitle: const Text('Episode 4 of 12 · Resume where you left off'),
          trailing: const Icon(Icons.play_arrow),
          onTap: () {},
        ),
      );
}
