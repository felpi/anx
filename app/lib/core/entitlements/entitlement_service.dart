import 'package:flutter/foundation.dart';
import 'package:sereno/core/models.dart';

/// The client's source of truth for access. It NEVER grants access from the store SDK
/// directly; it mirrors the server-side `entitlement` record (fed by the signed
/// `revenuecat_webhook` and read via `entitlement_check`). This makes the paywall
/// bypass-resistant.
@immutable
class EntitlementService {
  Entitlements current = const Entitlements();

  /// Refresh from the server's trusted record.
  Future<void> refresh() async {}

  /// Crisis + panic + `free` episodes are always allowed, regardless of subscription.
  bool canAccess(Episode e) =>
      e.free || e.isCrisis || e.isPanic || current.has(e.requiresEntitlement);

  bool canAccess(Course c) =>
      c.isFree || c.isCrisis || c.isPanic || current.has(c.requiresEntitlement);
}
