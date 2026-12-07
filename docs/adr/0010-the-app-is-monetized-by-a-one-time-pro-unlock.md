# The app is monetized by a one-time Pro unlock

The app stays free, with no ads. A single non-consumable in-app purchase, `pro`, unlocks extras. Nothing free today becomes paid.

People play standing at the board with the phone set down. An ad between two visits gets in the way at the worst moment. The store listings promise "Free. No ads.", and the Data safety form says "No ads SDK". An ad network would add an advertising ID, a GDPR consent banner and a heavier Data safety form, for a few euros a month from a niche audience. A subscription needs a service that costs every month; the app is offline, and only accounts cost anything (the server). A one-time purchase is what people expect to pay for a tool.

Purchases go through the stores (`in_app_purchase`: Google Play Billing, StoreKit). The web version offers no purchase. The app trusts the store's answer on the device, with no server-side receipt check: a few cracked unlocks cost less than running and securing a verification service.

## Considered options

- **Ads (AdMob), with a paid "remove ads".** Breaks the listing's promise and the play experience; consent and data declarations; low revenue.
- **Subscription.** Recurring revenue, but no recurring value to justify it; poor reviews for a scorer.
- **Paid app.** No free trial on Play; far fewer installs.
- **One-time Pro unlock** (chosen).

## Consequences

- Publishing paid content in the EU makes the developer a trader under the DSA: Play and the App Store show the trader's name, address, phone and email publicly.
- Store listings, Data safety and App Privacy must stop saying "no in-app purchases".
