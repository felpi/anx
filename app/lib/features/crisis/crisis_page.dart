import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sereno/core/models.dart';

/// Crisis & Emergency support. Localized hotlines by country + language. NEVER
/// paywalled; this is the app's safety net and is a UX-audit focus (reachability).
class CrisisPage extends StatefulWidget {
  const CrisisPage({super.key});
  @override
  State<CrisisPage> createState() => _CrisisPageState();
}

class _CrisisPageState extends State<CrisisPage> {
  // Placeholder seed. In production this is fetched/filtered by detected country
  // (from device locale / IP) and rendered bilingual.
  static const _hotlines = [
    CrisisResource(id: 'es_112', type: CrisisType.emergency, countryCode: 'ES',
        name: LocalizableString(en: 'Emergency (112)', es: 'Emergencias (112)'),
        phone: LocalizableString(en: '112', es: '112'), isEmergency: true),
    CrisisResource(id: 'es_teldefi', type: CrisisType.hotline, countryCode: 'ES',
        name: LocalizableString(en: 'Teléfono de la Esperanza', es: 'Teléfono de la Esperanza'),
        phone: LocalizableString(en: '717 003 717', es: '717 003 717'),
        notes: LocalizableString(en: '24/7 emotional support', es: 'Atención emocional 24/7')),
    CrisisResource(id: 'us_988', type: CrisisType.hotline, countryCode: 'US',
        name: LocalizableString(en: '988 Suicide & Crisis Lifeline', es: 'Línea 988'),
        phone: LocalizableString(en: '988', es: '988'),
        notes: LocalizableString(en: 'Call or text, 24/7, free & confidential',
            es: 'Llama o envía texto, 24/7, gratis y confidencial')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crisis & Emergency / Crisis y Emergencia')),
      body: ListView(
        children: [
          _disclaimer(context),
          const SizedBox(height: 16),
          ..._hotlines.map((h) => _HotlineTile(resource: h)),
        ],
      ),
    );
  }

  Widget _disclaimer(BuildContext context) => Card(
        color: Colors.orange.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('This app supports general wellness and is not a substitute for '
              'professional care. If you or someone else is in immediate danger, call '
              'local emergency services. / Esta app no sustituye la atención '
              'profesional. En caso de peligro inmediato, llama a los servicios de '
              'emergencia locales.',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      );
}

class _HotlineTile extends StatelessWidget {
  const _HotlineTile({required this.resource});
  final CrisisResource resource;
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.call),
          title: Text(resource.name.en ?? resource.name.es ?? ''),
          subtitle: Text('${resource.phone.en ?? ''} ${resource.notes?.es ?? ''}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _call(context),
        ),
      );

  Future<void> _call(BuildContext context) async {
    // Launch the system dialer for the hotline; crisis help is one tap.
    final phone = resource.phone.en ?? resource.phone.es ?? '';
    // await _Dialer.open(phone: phone);  // use a dialer plugin
    HapticFeedback.mediumImpact();
  }
}
