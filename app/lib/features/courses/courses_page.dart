import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sereno/core/models.dart';

/// Browsable catalog. Topics: Calming Anxiety, Panic Attacks, Sleep, Focus, Crisis
/// & Emergency, etc. Crisis/panic topics are not paywalled.
class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  static const _topics = [
    {'name': 'Calming Anxiety / Calmarme', 'icon': Icons.psychology},
    {'name': 'Panic Attacks / Ataques de pánico', 'icon': Icons.bolt, 'panic': true},
    {'name': 'Sleep / Dormir', 'icon': Icons.dark_mode},
    {'name': 'Focus / Concentración', 'icon': Icons.center_focus_strong},
    {'name': 'Crisis & Emergency / Crisis', 'icon': Icons.favorite, 'crisis': true},
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Practice / Práctica')),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const Text('Where should we start? / ¿Por dónde empezamos?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._topics.map((t) => _TopicTile(
                  name: t['name'] as String,
                  icon: t['icon'] as IconData,
                  panic: t['panic'] as bool? ?? false,
                  crisis: t['crisis'] as bool? ?? false,
                )),
          ],
        ),
      );
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({required this.name, required this.icon, this.panic = false, this.crisis = false});
  final String name;
  final IconData icon;
  final bool panic;
  final bool crisis;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: (panic || crisis) ? Colors.orange.shade100 : Theme.of(context).colorScheme.primaryContainer,
            child: Icon(icon),
          ),
          title: Text(name),
          subtitle: (panic || crisis)
              ? const Text('Free · available any time / Gratis · siempre disponible')
              : const Text('Member · / Miembro'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go('/courses'), // -> topic detail
        ),
      );
}
