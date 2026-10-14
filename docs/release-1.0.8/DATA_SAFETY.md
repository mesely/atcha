# Atcha HS 1.0.8 — Google Play "Data safety" answers

Prepared from what the app and the server actually do (not from what a typical
app does). Selman fills this in under **Play Console → App content → Data
safety**; nothing here is submitted by the build. If the code changes what is
collected, change this file first.

Privacy policy URL: `<base_url>/privacy/<lang>.html` (see `site/`, published
separately; see `PLAY_CONSOLE_STEPS.md` step 4).

## Top-level questions

| Question | Answer | Why |
|---|---|---|
| Does the app collect or share any of the required user data types? | **Yes, collects** | Account, content, photos, purchase status, diagnostics |
| Is all of the user data encrypted in transit? | **Yes** | HTTPS/TLS only; release builds refuse `http://` (`build_clients.sh`) |
| Do you provide a way for users to request that their data is deleted? | **Yes** | In-app: Settings → Delete account. Web: `<base_url>/delete/<lang>.html` (also by email) |
| Does the app use the Play "Families" / target children? | **No** | 18+ app (see `CONTENT_RATING.md`) |
| Independent security review? | No (don't claim one) | |

## Data types — collected

"Shared" below is the Play meaning: transferred to a third party. Service
providers that process data on Atcha's behalf (Supabase hosting, Firebase push
and crash delivery, Google Play Billing) are **not** "sharing" under Play's
definition, so every row is **Shared: No**. No data is sold, and none is used
for advertising or marketing.

| Play category → type | Collected | Shared | Required / optional | Purpose (Play wording) | Notes |
|---|---|---|---|---|---|
| Personal info → **Email address** | Yes | No | Required | Account management; App functionality | Sign-in with a one-time email code |
| Personal info → **Name** | Yes | No | Required | App functionality; Account management | First name / display name only |
| Photos and videos → **Photos** | Yes | No | Optional | App functionality | Profile photo, memories, time-capsule photo (1 per person). Private storage, short-lived signed links, readable only by the two partners |
| Messages → **Other in-app messages** | Yes | No | Optional | App functionality | Answers, notes and messages between the two partners. Not readable by staff |
| App activity → **Other user-generated content** | Yes | No | Optional | App functionality | Saved questions, memories, dates, time capsules (text up to 1000 characters) |
| App activity → **App interactions** | Yes | No | Required | Analytics; App functionality | A small closed list of events (e.g. "opened Today"), no content, no free text |
| App info and performance → **Crash logs** | Yes | No | Required | Analytics (stability) | Firebase Crashlytics: error type and stack only; the message is stripped in code |
| App info and performance → **Diagnostics** | Yes | No | Required | Analytics (stability) | Device model, OS and app version, added by Crashlytics |
| Device or other IDs → **Device or other IDs** | Yes | No | Required | App functionality | Firebase Cloud Messaging push token |
| Financial info → **Purchase history** | Yes | No | Optional | App functionality | Subscription status from Google Play (a store token); card details never reach Atcha |

## Data types — not collected

Location (approximate or precise), contacts, calendar, files and docs, audio,
videos, health and fitness, web browsing history, SMS/call logs, installed
apps, financial info other than purchase history, race, religion, sexual
orientation or other sensitive categories as *profile fields*, advertising ID.

> Note on the intimacy pack: the optional "spicy" question pack is content the
> couple opts into (both partners must agree). Atcha does not ask for or store
> sexual orientation or health data as profile attributes. Answers to questions
> are covered by "Other user-generated content" above.

## Security practices

- Data encrypted in transit: **Yes**.
- You can request data deletion: **Yes** (in-app and web page).
- Committed to follow the Play Families Policy: **No** (not a Families app).
- Data deletion: in-app Settings → Delete account removes profile, answers,
  messages and photos; the partner keeps what was already shared in the common
  space until the couple space is closed; provider backups expire on their
  standard schedule (stated in the privacy policy).

## Declarations that must match the app

- **No ads** (answer "No ads" under Ads).
- **Permissions**: INTERNET, POST_NOTIFICATIONS (Android 13+; asked at a
  sensible moment, never blocking), BILLING (from Play Billing). No location,
  contacts, microphone or camera permission is declared by the app; photos
  come through the system photo picker (`image_picker`).
- **Financial features**: none beyond in-app subscriptions.
- **Government apps / health / news**: no.
- **App access** (restricted features behind sign-in): yes — give the review
  account details from `REVIEW_ACCESS.md`.
