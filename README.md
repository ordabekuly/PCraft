# PCraft

**PCraft** helps you plan a desktop PC in tenge, compare components and keep multiple builds on your phone. The interface supports Қазақша, Русский and English. Use email and password, sign in with Google, or browse as a guest. The local catalog includes [24 component photos and renders](docs/PHOTOS.md). Open a product and tap its photo to zoom in.

| Welcome | Catalog | Budget match |
| --- | --- | --- |
| ![Guest entry](docs/welcome.png) | ![PCraft home](docs/home.png) | ![Gaming recommendation](docs/suggestion.png) |

## Run locally

Use Flutter with Dart 3.13.4 or compatible and a running emulator or connected device. Development environment tested with Flutter 3.47.5 on Windows and an Android Pixel 7 emulator.

```sh
flutter pub get
flutter run
```

If the Windows SDK path contains spaces and native hooks fail, use the project launcher. It maps a temporary drive while the command runs.

```powershell
.\tool\flutter.ps1 run
.\tool\flutter.ps1 test
.\tool\flutter.ps1 analyze
.\tool\flutter.ps1 build apk --debug
```

## Try it in three minutes

1. Choose a language and continue as a guest. Pull down on Home to refresh the catalog.
2. Open a graphics card and tap Compare. Select the second GPU from the menu to see the price gap. Tap a heart to save a product.
3. Open Smart Builder, set a 500,000 ₸ gaming budget and generate a suggestion. Inspect the cost and remaining funds before replacing the active build.
4. Swap a motherboard to see a socket or memory warning. Restore a compatible board, name the build, then add all eight parts to the cart.
5. Change the theme under Profile. Force-stop the app and reopen it. Verify the theme, saved builds, favorites and cart badge.
6. Disconnect the network and refresh. Cached parts stay available. Reconnect and tap Retry.

## How the app works

| Path | Responsibility |
| --- | --- |
| [lib/main.dart](lib/main.dart) | Loads settings and the last catalog before rendering, then refreshes in the background. |
| [lib/models/product.dart](lib/models/product.dart) | Parses integer and decimal prices via `num.toDouble()` and formats tenge. |
| [lib/providers](lib/providers) | Shares catalog state, preferences, favorites, named builds and cart quantities with ChangeNotifier. |
| [lib/services/builder.dart](lib/services/builder.dart) | Searches eight component groups. Rejects over-budget combinations and checks socket, memory, clearances, board format, cooling and estimated power. |
| [lib/screens](lib/screens) | Implements onboarding, search with a 300 ms debounce, product comparison, shopping and location selection. |
| [lib/widgets/hardware.dart](lib/widgets/hardware.dart) | Draws installed parts with CustomPainter. ProductPhoto uses bundled photos for offline access. |
| [test](test) | Checks model parsing, build logic, persistence, retry and navigation at 320, 412 and 900 logical pixels. |

## Data and limitations

The [sample catalog](assets/products.json) contains 24 illustrative items. [CatalogApi](lib/services/catalog_api.dart) requests JSON from the public GitHub Contents REST endpoint and falls back to the last successful response or the bundled file. A different endpoint can be passed with `--dart-define=CATALOG_URL=https://example.org/products.json` using the same schema and stable IDs.

Prices, specifications, scoring weights and store pins are for demonstrations. They do not represent verified stock, benchmarks or buying advice. The build estimate includes a 25% power margin. Check exact manufacturer specifications before purchasing. Reservations, checkout and cross-device synchronization are outside this version.

Nearby stores use optional approximate location or a manual Almaty reference point. Distances are calculated locally in a straight line. Tapping a demo store opens its coordinates in an external map.

## Firebase Authentication

The configured app uses Firebase Authentication for password registration and sign-in, display names, password reset links, email verification, Google login, session restoration and sign-out. To verify an email, go to Profile, send the link, follow it, then tap Check status. For password recovery, open Continue with email → Forgot password. Firebase handles the reset link. The optional remember-email checkbox stores the address in Flutter Secure Storage. PCraft never writes passwords to preferences.

Cart items, favorites and builds are local to the current device and user. The signed-in profile offers a one-time import from the guest workspace.

### Running a fresh clone

Guest mode runs without configuration. To enable sign-in on another machine, copy your local `assets/config/firebase.json` or create it using [the example](docs/firebase.example.json). The file is ignored by Git and bundled into the app at build time. Only use Firebase **client** configuration. Never include service-account credentials, passwords, OAuth client secrets or private signing keys.

1. Enable the Email/Password and Google providers in Firebase Authentication.
2. Register Android package `kz.pcraft.pcraft` and its signing certificate. Each debug keystore and your release key have different fingerprints. For Google sign-in use the OAuth **web** client ID as `serverClientId`.
3. For iOS register bundle ID `kz.pcraft.pcraft`. Supply the iOS client ID and match its reversed form in `ios/Runner/Info.plist`. Build and test with Xcode on macOS.
4. For web, supply the Firebase web client values and authorize your development or deployment domain. No hosting is required for local development.
5. Rebuild the app. Values are read by [Account.init](lib/services/account.dart). An unconfigured project keeps the guest flow accessible.

### Verification

Run `flutter test` for the offline widget and unit tests. The optional integration test below requires a **fresh disposable Android emulator**, internet access and a configured Firebase project. It changes onboarding preferences on that emulator and registers a randomly named test account, then removes the account in teardown. It does not send mail.

```sh
flutter test integration_test/account_test.dart -d emulator-5554 --dart-define=LIVE_AUTH_TEST=true
```
