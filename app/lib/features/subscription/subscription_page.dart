import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:sereno/core/config/app_config.dart';

/// Paywall. RevenueCat manages plans/trials/restoration/cancellation. Access is
/// decided server-side (entitlement_check), not by the store SDK locally, so a
/// jailbreak/bypass cannot grant access. Crisis & panic content is always free.
class SubscriptionPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Membership / Membresía')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RestoreAndCancel(),
          const SizedBox(height: 16),
          // RevenueCat offerings (starter/premium × monthly/annual). In production
          // this is a `FutureProvider` over Purchases.getOfferings().
          _PlanCard(id: 'starter.monthly', title: 'Starter — monthly'),
          _PlanCard(id: 'premium.monthly', title: 'Premium — monthly', recommended: true),
          _PlanCard(id: 'premium.annual', title: 'Premium — annual'),
          const SizedBox(height: 16),
          Text(
            'Crisis & Emergency help is always free. / La ayuda de crisis y '
            'emergencia siempre es gratuita.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: const Color(0xFF595959), fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.id, required this.title, this.recommended = false});
  final String id, title;
  final bool recommended;
  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          title: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(title),
            if (recommended)
              const Label(color: Colors.teal, child: Text('Best / Recomendada')),
          ]),
          subtitle: const Text('Billed via your app store / Se cobra a tu tienda'),
          trailing: FilledButton(
            child: const Text('Subscribe'),
            // RevenueCat purchase -> server webhook -> entitlement record -> client
            // re-pulls access. See docs/SUBSCRIPTION.md.
            onPressed: () => _PurchasesFlutter.purchaseProduct(id),
          ),
        ),
      );
}

class _RestoreAndCancel extends StatelessWidget {
  const _RestoreAndCancel();
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () async {
                final info = await Purchases.restorePurchases();
                if (info != null) Purchases.setCustomerInfo(info);
              },
              child: const Text('Restore / Recuperar'),
            ),
          ),
          Expanded(
            child: TextButton(
              onPressed: () {}, // open store subscription management
              child: const Text('Manage / Gestionar'),
            ),
          ),
        ],
      );
}

class Label extends StatelessWidget {
  const Label({super.key, required this.child, this.color = Colors.teal});
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
          child: child,
        ),
      );
}

// Minimal sketch of the RevenueCat calls used by the page.
class _PurchasesFlutter {
  static Future<void> purchaseProduct(String productIdentifier) async {
    // final offerings = await Purchases.getOfferings();
    // final pkg = offerings?.allPackages.firstWhere((p) => p.identifier == productIdentifier);
    // final p = await Purchases.purchasePackage(pkg!);
    // if (p?.customerInfo != null) /* server webhook updates entitlement */;
  }
}
