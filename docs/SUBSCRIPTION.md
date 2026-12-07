# Subscriptions — RevenueCat (iOS + Android)

## Why RevenueCat
- One entitlement model across App Store + Play Store, with trials, restoration,
  webhooks, and store-compliance helpers (HSA/FSA, gifting, promotional pricing).
- Client never grants itself entitlements: the `entitlement_check` Lambda is the single
  source of truth, fed by the **server-signed** `revenuecat_webhook` Lambda.

## Entitlements & plans (contract: backend/lambda/revenuecat_webhook/plans.json)
```jsonc
{
  "plans": [
    { "id": "starter",       "entitlements": ["Starter"],       "trialDays": 7,  "priceMonthly": 4.99,  "priceAnnual": 39.99 },
    { "id": "premium",       "entitlements": ["Premium"],       "trialDays": 14, "priceMonthly": 9.99,  "priceAnnual": 69.99 },
    { "id": "premium_family","entitlements": ["PremiumFamily"], "trialDays": 14, "priceMonthly": 12.99, "priceAnnual": 99.99 }
  ]
}
```
> Prices are placeholders; configure actual SKUs in each store and RevenueCat. The
> client only knows entitlement names, not price.

## Gating
- Content has `requiresEntitlement` ("Premium"/"Starter"/null) and `free`/`isCrisis`/
  `isPanic`. A course/episode is unlocked if `free`, or if `isCrisis`/`isPanic`, or the
  user's entitlements from `entitlement_check` include the required one.
- **Never gate crisis or panic content.**
- Gate check happens client-side (fast UI) **and** server-side on media URL issuance — a
  jailbroken client cannot fetch a paywalled signed URL without a server record.

## Webhook (server-signed)
`revenuecat_webhook` Lambda receives `subscription_changed`/`customer.deleted`/
`promotion.applied`, verifies RevenueCat signing secret, and upserts `entitlement` in
DynamoDB (status, entitlements, plan, currentPeriodEnd). This is the durable, tamper-
free entitlement record. Idempotent on event id.

## Store submission checklist
- Restore-purchases button; manage-subscription / cancel links.
- 3-month "trial then full price" disclosures; price + renewal terms shown.
- Crisis disclaimer + "not medical advice" copy in relevant listings.
- Privacy manifest + App Store privacy labels; age rating; Play Data Safety.
- Test with sandbox accounts for both stores and verify entitlements post-trial.
</content>
</result>
