# Screenshot harness: states not coverable yet

Every state the brief asked the harness for now has a `shot(...)`: the
welcome story pages, partner left, the profile header and avatar upload,
themes and theme detail, guides, the Saved shelf, the memories gallery and
insights, illustrated empty states, store loading. Add a line here when a
new state can't be rendered yet, and delete it once it can.

## Coverable later with more fake support

| State | What it needs |
|---|---|
| Notification preferences failing to load | `FakeSettingsRepository` fetch failure (the fake only fails writes) |
| Onboarding name save failing | `FakeOnboardingRepository.failSave` shot (supported; not yet declared) |
| Text composer with the keyboard up | a fake keyboard inset (`viewInsets`) and a drawn keyboard; Flutter tests cannot render the system keyboard |

## Limits of the evidence

- A `fullPage` shot is height-capped (7200 px at @2): at 2× text the bottom
  of very long pages (the Play hub's guides shelf, Insights) is not in the
  PNG. Those sections are covered by the overflow check (an overflow fails
  the shot) and by phone-height shots of the same widgets.
