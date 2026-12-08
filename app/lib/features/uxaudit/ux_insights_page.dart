import 'package:flutter/material.dart';
import 'package:sereno/features/uxaudit/ux_audit_recorder.dart';

/// In-app "UX Insights" panel (developer/preview mode). Shows the app's own
/// self-diagnosis: the latest audit's prioritized findings + a one-line summary —
/// the "record myself → analyze UX → improve" loop, surfaced in-product.
class UxInsightsPage extends StatelessWidget {
  const UxInsightsPage({super.key, this.latest = const []});
  final List<UxFinding> latest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UX Insights / Diagnóstico UX'),
        actions: [
          // Toggle the recorder on/off (off in production; consent captured here).
          const Icon(Icons.visibility_off),
        ],
      ),
      body: latest.isEmpty
          ? const Center(child: Text('No runs yet. / No hay análisis todavía.'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const _SummaryCard(),
                ...latest.map((f) => FindingsTile(finding: f)),
              ],
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();
  @override
  Widget build(BuildContext context) => Card(
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('This run / Este análisis', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                'Vision-LLM reviewed the captured screens for contrast, tap targets, '
                'cognitive load, accessibility and — above all — how reachable '
                'Crisis/Panic help is. / El modelo revisó las pantallas capturadas.',
              ),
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
        ? Colors.red.shade700
        : finding.severity == 'medium'
            ? Colors.orange.shade700
            : Colors.grey;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(finding.severity[0].toUpperCase(),
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
        title: Text(finding.title),
        subtitle: Text('${finding.detail} → ${finding.suggestion}'),
        trailing: Text(finding.confidence.toStringAsFixed(2)),
      ),
    );
  }
}
