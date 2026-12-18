# PCraft

**PCraft** helps you plan a desktop PC in tenge, compare components and keep multiple builds on your phone. The interface supports Қазақша, Русский and English. Guest mode works without an account.

| Welcome | Catalog | Budget match | Your build |
| --- | --- | --- | --- |
| ![Guest entry](docs/welcome.png) | ![PCraft home](docs/home.png) | ![Gaming recommendation](docs/suggestion.png) | ![A complete build](docs/builder.png) |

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
| [lib/widgets/hardware.dart](lib/widgets/hardware.dart) | Draws the case and installed parts using CustomPainter. |
| [test](test) | Checks model parsing, build logic, persistence, retry and navigation at 320, 412 and 900 logical pixels. |

## Data and limitations

The [sample catalog](assets/products.json) contains 24 illustrative items. [CatalogApi](lib/services/catalog_api.dart) requests JSON from the public GitHub Contents REST endpoint and falls back to the last successful response or the bundled file. A different endpoint can be passed with `--dart-define=CATALOG_URL=https://example.org/products.json` using the same schema and stable IDs.

Prices, specifications, scoring weights and store pins are for demonstrations. They do not represent verified stock, benchmarks or buying advice. The build estimate includes a 25% power margin. Check exact manufacturer specifications before purchasing. Reservations, checkout and cross-device synchronization are outside this version.

Nearby stores use optional approximate location or a manual Almaty reference point. Distances are calculated locally in a straight line. Tapping a demo store opens its coordinates in an external map.

## Optional Supabase sign-in

For email and Google sign-in, configure a Supabase project, enable the providers and allow the mobile redirect `kz.pcraft.pcraft://login-callback/`. Configure the provider credentials in Supabase. Run with the project's publishable client key.

```sh
flutter run --dart-define=SUPABASE_URL=https://PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=PUBLIC_CLIENT_KEY
```

Keep administrative keys and OAuth secrets out of the app and repository. Sessions use secure storage. Shopping data stays in a separate local workspace for each account. After signing in, use Profile to import guest data once. The default build uses guest access. Supabase sign-in needs an external project and has not been live-tested.
