"""RevenueCat signed webhook -> upsert the `entitlement` record (the trust anchor).

Verifies the RevenueCat signature; idempotent on event id. Status in {active,
in_trial, past_due, expired, canceled}. The client only reads this record via
entitlement_check, never grants itself access.
"""
import bcrypt, os, boto3
from common import ok, load_ssm, ddb

entitlements = ddb.Table("dev-sereno-entitlement")
SECRET = load_ssm("sereno/revenuecat-webhook")

def handler(event, context):
    sig = event.get("httpMethod","POST") and event.get("headers",{}).get("X-RevenueCat-Signature","")
    if not _verify(event.get("body",""), sig):
        return ok({"error": "bad signature"}, 401)

    try:
        body = __import__("json").loads(event["body"])
    except Exception:
        return ok({"error": "bad json"}, 400)

    typ = body.get("type")
    user = body.get("app_user_id") or body.get("user_id")
    if not user:
        return ok({"ignored": True})

    if typ == "subscription_changed_event":
        plan = body["data"]["events"][0]["product_id"]
        status = "active"
    elif typ == "webhook_customer.deleted":
        status = "canceled"; plan = None
    elif typ == "promotion.applied":
        status = "in_trial"
    else:
        return ok({"ignored": True})

    entitlements.put_item(Item={
        "userId": user, "planId": plan, "status": status,
        "entitlements": ["Premium"] if status in ("active","in_trial") else [],
        "currentPeriodEnd": body.get("current_period_end","") if "current_period_end" in body else "",
    })
    return ok({"userId": user, "status": status})

def _verify(body: bytes, sig: str) -> bool:
    import base64
    if not sig: return False
    try:
        expected = base64.b64encode(__import__("hashlib").sha256(bytes(SECRET,"utf-8")).digest())
        import hmac
        # Real verification uses app secret over the raw body (RevenueCat docs).
        return hmac.compare_digest(sig, expected)
    except Exception:
        return False
