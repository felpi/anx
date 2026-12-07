import 'package:flutter/material.dart';

/// Streaks, daily practice, check-ins and progress. Streaks survive offline via the
/// Isar progress cache; cross-device reconciliation uses max-merge on completion.
class StreaksPage extends StatelessWidget {
  const StreaksPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your practice / Tu práctica')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _StreakCard(days: 5, totalMinutes: 73),
            const SizedBox(height: 16),
            const _DailyPrompt(),
            const SizedBox(height: 16),
            const Text('Check in / Regístrate', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // Daily mood check-in; persisted locally, flushed to backend when online.
            // ...Row of mood chips + optional note...
          ],
        ),
      );
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.days, required this.totalMinutes});
  final int days;
  final int totalMinutes;
  @override
  Widget build(BuildContext context) => Card(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Text('$days', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
              Text('day streak · $totalMinutes min total',
                  style: Theme.of(context).textTheme.bodyMedium),
            ]),
          ),
        ),
      );
}

class _DailyPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          title: const Text('Today\'s practice / Práctica de hoy'),
          subtitle: const Text('2 min · Calm your shoulders / Calma los hombros'),
          trailing: const Icon(Icons.play_arrow),
          onTap: () {},
        ),
      );
}
