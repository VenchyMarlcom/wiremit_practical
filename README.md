# Wallet practical

A Flutter app with three parts: a dashboard, adding a card to Apple Wallet or Google Wallet, and verifying identity with a liveness check. Everything is mocked, so there is no backend.

- [DECISIONS.md](DECISIONS.md): what I decided and why
- [AI_USAGE.md](AI_USAGE.md): what I used AI for

## Run it

You need Flutter stable and an Android emulator or phone.

```bash
git clone https://github.com/VenchyMarlcom/wiremit_practical.git
cd wiremit_practical
flutter pub get
flutter run
```

"Show details" on the card asks for your fingerprint or PIN, so the device needs a screen lock.

## Run the tests

```bash
flutter analyze
flutter test
cd packages/wm_ui
flutter test
```

CI runs the same checks on every push.

## Tested on

- Android emulator: Pixel 8 Pro
- Android phone: Samsung Galaxy S21+, Android 13

I have not run the iOS build.

## Debug switches

All of these are in **Profile > Reviewer tools**.

| Switch | What it does |
|---|---|
| Make the dashboard fail | Reloads Home with the error state. Turn it off and tap Try again |
| Make the card not eligible | Adding the card to a wallet fails |
| Liveness check result | Pass, Fail or Time out |
| Approve my identity | Moves the identity status to Verified |
| Component gallery | Every component in its states, in light and dark |

In the wallet flow, any 6-digit code works except `000000`. Three wrong codes end the flow.

## Architecture

```
JSON -> DTO -> domain models -> repository -> controller -> screen
```

| Folder | What is in it |
|---|---|
| `packages/wm_ui` | Tokens and reusable components. Knows nothing about the app |
| `lib/domain` | Plain models and the repository interface |
| `lib/data` | JSON mapping and the mock repository |
| `lib/state` | Controllers with the app's logic |
| `lib/features` | Screens, which show state and pass on taps |
| `lib/core` | Formatters, settings storage and device authentication |

Patterns used:

- **Repository:** screens depend on `AccountRepository`, not on the JSON file. A real API would be one new class.
- **Adapter:** `DeviceAuth` and `SettingsStore` wrap plugins behind small interfaces, so tests can replace them.
- **State management:** Provider with `ChangeNotifier`. It is small, and I already know it well.

Money is stored in cents as an `int`, because a `double` cannot hold every cent value exactly.

## Packages

| Package | What it does | Why I chose it | Cost to remove |
|---|---|---|---|
| `material_ui` | Flutter's Material widgets | Since Flutter 3.47 these ship as a package from the Flutter team. I build my own components on top | High: every screen uses it |
| `provider` | Shares state with widgets | Small, and allowed by the brief | Medium: each screen that reads state changes |
| `flutter_secure_storage` | Saves theme and hidden balance | Allowed by the brief, and avoids adding a separate settings package | Low: one class |
| `local_auth` | Fingerprint, face or PIN prompt | Needed for "Show details" | Low: one class |

## Privacy

- The card number is masked. "Show details" needs biometrics or the device PIN, and hides again after 30 seconds or when you leave the app.
- On Android 13 and later the app is hidden in the app switcher. On older versions this also blocks screenshots.
- Card data is never logged.
- The identity flow uses a placeholder camera. No photo is taken or stored, so there is nothing to encrypt yet.

## Performance

- The activity list uses `ListView.builder`, so it only builds the rows on screen and not all 1,000.
- The app reads two saved settings before the first frame. That costs a little startup time, but it never flashes the wrong theme or a balance the customer hid.
- Startup time: 0.8 seconds until the first frame is built and 1.0 second until it is on screen, in profile mode on the Galaxy S21+ (`flutter run --profile --trace-startup`).
- What I improved: `WmAmount` measured all 10 digits every time it was drawn, for every row in the activity list. The widths are now measured once per font weight and cached. I have not measured the difference in DevTools yet.

## UX rationale

### Principles

- **One main action per step (Hick's law).** Each step in both flows has one filled button. Anything else is a quieter text button.
- **Big, easy targets (Fitts's law).** Main buttons are full width and at least 52 high.
- **Progressive disclosure.** The card shows only its last four digits until you ask for more and prove it is you.
- **Show what is happening (Nielsen).** Loading, adding and submitting each have their own state, and activity always says Paid, Pending, Failed or Cancelled.
- **Familiar patterns (Jakob's law).** Tabs at the bottom and pull to refresh work the way people expect.

### Designing for trust

I trust an app with my money when:

- it shows me the fee and the final amount before I press send
- it shows the person's name, so I know I've got the right number
- it tells me straight away whether the money went, is pending or failed
- it asks for my fingerprint or PIN before anything big happens
- when something fails, it tells me where my money is, not just "Error"

This app does not send money, but the same ideas shaped it. You see which card you are adding before you confirm. Card details need your fingerprint or PIN. Every payment shows its status. And if the dashboard fails to load, it says your money is safe before it asks you to try again.

### Palette

Teal feels calm and trustworthy without looking like every blue banking app. Success is a yellower green so it does not get confused with teal, and every status has a text label, so colour is never the only signal.

I calculated the contrast of every text colour against both backgrounds. The lowest is 5.39:1, above the 4.5:1 that WCAG AA asks for. A test in `wm_ui` checks this on every push.

### Apps I aspire to match

- **inDrive: no surprises.** I see the price, the driver and the rating before I agree to anything. I wanted adding a card to feel the same.
- **Duolingo: one thing at a time.** Each screen asks one small thing and tells me straight away how I did. The liveness check works that way: one prompt, a small vibration when it passes, and clear advice when it does not.
- **Instagram: it never feels stuck.** There is always something on screen while the rest loads. My dashboard shows skeletons, and keeps the last balance if a refresh fails.

### One deliberate deviation

The wireframe says "Verify your identity to unlock your card", but Flow A adds the card without verifying first. Telling people their card is locked when it works would damage trust, so the banner says verifying raises your limits.

### Form against function

Poppins is in the brief, but its digits have different widths, so amounts in a list do not line up. I kept the font and added spacing after the narrow digits. They look slightly looser, but balances are easier to compare, and for money that matters more.

## Assumptions

- A customer can add their card before verifying their identity.
- Identity and wallet status reset when the app restarts.
- The card number, spending limits and card terms are made up.
- Activity times are relative to now, so the sample data always looks recent.

## Wallet button guidelines

I followed [Google Wallet's brand guidelines](https://developers.google.com/wallet/generic/resources/brand-guidelines) and [Apple's Add to Apple Wallet guidelines](https://developer.apple.com/wallet/add-to-apple-wallet-guidelines/) for the wording, the black button and its size. Both companies require their own official button, which I have not added. Mine uses a plain icon as a placeholder.

## Not finished

- Real camera, camera permissions and file upload
- Encrypting and deleting captured images
- Official Apple and Google wallet buttons
- Testing on iOS

## With more time

I would do the list above in that order, then test with a screen reader and with real users on slow phones and poor network.
