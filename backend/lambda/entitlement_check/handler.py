"""Server-side authz: the single source of truth for access.

Called by the client (AppSync resolver `entitlementStatus`) AND by the media-URL
signing resolver. Reads the `entitlement` record (written only by the signed
RevenueCat webhook). Crisis/panic content is ALWAYS allowed regardless of record.
"""
import boto3
from common import ok, ddb

entitlements = ddb.Table("dev-sereno-entitlement")
FREE_ALWAYS = {"crisis", "panic"}  # topicId or flag that is never paywalled

def handler(event, context):
    user_id      = event.get("userId")
    crisis_panic = event.get("isCrisisPanic", False)
    free         = event.get("free", False)

    if crisis_panic or free:
        return ok({"allowed": True, "reason": "crisis-or-free"})

    rec = entitlements.get_item(Key={"userId": user_id}).get("Item", {}) if user_id else {}
    held = set(rec.get("entitlements", []) or [])
    if rec.get("status") == "in_trial":
        held.add("*")
    req = event.get("requiresEntitlement")
    allowed = req is None or req in held or "*" in held
    return ok({"allowed": allowed, "held": sorted(held), "status": rec.get("status")})
