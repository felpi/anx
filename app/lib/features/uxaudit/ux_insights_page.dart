import 'package:flutter/material.dart';
import 'package:sereno/features/uxaudit/ux_audit_recorder.dart';

/// In-app "UX Insights" panel (developer/preview mode). Lets you watch the app's
/// own self-diagnosis: the latest audit, its prioritized findings, and a one-line
/// "what to improve" summary. The feedback loop the product asks for.
class UxInsightsPage extends StatelessWidget {
  const UxInsightsPage({super.key, this.latest});
  final List<UxFinding> latest = const [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('UX Insights / Diagnóstico UX'), actions: [
        // Toggle the recorder on/off (off in production; consent captured here).
        const Icon(Icons.visibility_off),
      ]),
      body: latest.isEmpty
          ? const Center(child: Text('No runs yet. / No hay análisis todavía.'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _SummaryCard(),
                ...latest.map((f) => FindingsTile(finding: f)),
              ],
            );
    }
  }
}

class _SummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('This run / Este análisis', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Vision-LLM reviewed the captured screens for framing, contrast, '
                  'tap-targets, cognitive load, accessibility and — above all — how '
                  'reachable Crisis/Panic help is. / El modelo revisó las pantallas '
                  'capturadas.',
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      );
}

class FindingsTile extends StatelessWidget {
  const FindingsTile({required this.finding});
  final UxFinding finding;
  @override
  Widget build(BuildContext context) {
    final color = finding.severity == 'high'
        ? Colors.red[700]
        : finding.severity == 'medium'
            ? Colors.orange[700]
            : Colors.grey;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(child: Text(finding.severity[0], color: color)),
        title: Text(finding.title),
        subtitle: Text('${finding.detail} → ${finding.suggestion}'),
        trailing: Text(finding.confidence.toStringAsFixed(2)),
      ),
    );
  }
}
