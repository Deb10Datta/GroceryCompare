# Compare Grocery — Project Guide

A Flutter app that compares grocery prices, coupons, and payment offers across quick-commerce platforms without a backend. The app runs entirely on-device with mock data, making it ideal for demonstrating price-comparison flows, persistent state, and honest UX patterns.

## What's here

- **Seven mock platforms**: Blinkit, Zepto, Swiggy Instamart, BigBasket, JioMart, Amazon Fresh, Flipkart Minutes (simulated; not real APIs)
- **On-device persistence**: profile, cart, bookmarks, order history via `hydrated_bloc`
- **Live serviceability**: PIN-code validation via India Post API; offline fallback via postal-prefix heuristics
- **Hidden store sessions**: WebViews opened per-platform, mirroring the in-app cart in the background (Android/iOS only)
- **Honest checkout**: no pre-fill APIs exist, so handoff is a curated list + coupon code + deep links + real store's site
- **Real product photos**: hotlinked from Open Food Facts / Wikimedia Commons where a confident match exists, emoji tile otherwise; refreshed weekly by CI

## Architecture

### State management — Bloc & Cubit

- `ProfileBloc` — user identity, contact, delivery area, preferences (persisted via `hydrated_bloc`)
- `CartBloc` — cart items (productId → qty), synced to hidden store sessions
- `SavingsBloc` — order records and savings accrued (persisted)
- `BookmarkBloc` — per-product favorites (persisted)
- `CategoryFilterCubit` — the user's favorite category (ephemeral)
- `ThemeModeCubit` — light/dark/system preference (persisted)
- `CustomPlatformsCubit` — user-added grocery stores (persisted)

All persisted blocs use `HydratedBloc` or `HydratedCubit` with hydrated_bloc's storage. On app launch, the ProfileBloc state drives router logic: incomplete onboarding → redirect to `/onboarding`; complete → go to `/home/dashboard`.

### Data & repositories

- `CatalogRepository` — read-only mock catalog (platforms, products, prices, coupons, payment offers). Exposes unmodifiable lists so the app cannot corrupt the catalog by accident.
- `PlatformSessionManager` — owns hidden WebViews (Android/iOS only). Lifecycle tied to app's session and reopens on every PIN-code change.
- `PincodeService` — live India Post API lookups for PIN-code validation & locality resolution; falls back to postal-prefix heuristic when the network is down.

**Product photos** — `mockProductImages` in [lib/data/mock/mock_product_images.dart](lib/data/mock/mock_product_images.dart) maps `familyId` → `ProductImageInfo` (url, attribution, sourceUrl), read via `CatalogRepository.imageInfoFor()`. It's a **generated file**: [tool/refresh_product_images.dart](tool/refresh_product_images.dart) sources branded goods from Open Food Facts' search-a-licious API and unbranded produce from Wikimedia Commons, behind a brand/name confidence gate. Families with no confident match are simply absent, and `AppIconTile` falls back to the product emoji (also its `errorBuilder`, so a dead hotlink degrades the same way). A weekly GitHub Actions job re-runs the script and auto-commits changes to `dev_branch`.

Caveat worth knowing: the confidence gate is text-matching only, so some matches are visibly wrong (a milk carton rendering as a night-sky illustration). Skim the generated diff occasionally — a bad week is a one-file revert.

### Domain logic

- `CartComparator` — takes a cart and platforms, returns totals with coupons & payment offers applied, sorted cheapest-first. Asserts it never sees a hand-added platform (they carry no price data). 
- `LocationAvailability` — maps PIN codes & localities to which platforms deliver there (curated, no public API).
- `SavingsTiers` — the gamified savings badge tiers (Rookie → Legend) based on total saved.
- `BestOffer` — picks the coupon/payment combo that saves the most for a given platform.

### Navigation & routing

- `GoRouter` — onboarding redirect, bottom-nav shell, deep links to product detail. Refresh stream watches ProfileBloc so PIN/location changes can redirect if needed.
- Routes: `/onboarding`, `/home/{products,cart,bookmarks,dashboard}`, `/product/:id`, `/account`.

### Presentation

Every screen is a StatelessWidget reading from blocs (no local state). Dashboard, products, cart, and checkout are the main flows.

**Account screen** — editable mirror of all onboarding data (name, sex, vibe, contact, delivery area, favourite category, payment methods). Avatar is an uploaded photo (via image_picker) or the vibe's emoji. Changing the vibe plays a 3-second celebration (confetti, rising hearts, sparkles, etc.).

**Store coverage card** — single source of truth for which platforms serve the user's PIN. Lists serviceable stores, offers a "Verify on Google" button, and lets users add stores by hand (with a confirmation dialog). Hand-added stores show a note: they're not in our data, so check them manually.

**Theme wave toggle** — seascape control in the app bar. Animates a sun setting into a moon rising over rolling tides; respects reduced-motion; keyboard-focusable with a visible focus ring.

## Security & privacy

**Principles**
- PII is kept on-device only (not sent to any platform).
- Transport is HTTPS-only; cleartext URLs are upgraded to HTTPS on-input.
- Hidden WebViews run with JS enabled; navigation is restricted to http/https/about schemes only (no `intent:`, `file:`, `javascript:`, `data:`).
- Photos uploaded for avatars are downscaled (512px, q80), stored in hydrated storage as base64 on-device, never shared.

**Known gap**
- Encryption-at-rest is not yet implemented (data in hydrated_bloc/localStorage is plaintext). Document as "OPEN" in security reviews; this is a demo app, not production.

## Development conventions

### File structure

```
lib/
  data/
    models/         Plain data classes (Product, Coupon, UserProfile, …)
    mock/           Static mock catalog data (mockPlatforms, mockProducts, …)
    repositories/   CatalogRepository (the one seam to swap in a real API)
    services/       PincodeService (India Post), PlatformSessionManager (WebViews)
  domain/           Pure business logic (CartComparator, BestOffer, …)
  blocs/            State management (ProfileBloc, CartBloc, …)
  core/
    theme/          App palette and ThemeData builders
    utils/          Currency formatting, contact validators, safe URL launch
    router/         GoRouter setup
  presentation/
    screens/        One folder per screen, with screen-local widgets
    widgets/        Shared widgets (FloatingTile, ProfileAvatar, …)
  app.dart          Bloc/repo providers + MaterialApp.router
  main.dart         Entry point, hydrated storage init
test/               Unit tests (no widget tests yet)
integration_test/   Screenshot walkthrough for README
```

### Code style

- No comments unless the *why* is non-obvious (a hidden constraint, a workaround for a framework bug, an invariant that would surprise a reader).
- Naming: one action per method; `toggle()` becomes `setDark(bool)` when it needs to be predictable; `_private` fields within a class, not for underscore-mania.
- Errors explain what went wrong and how to fix it — no apologies, no vagueness (example: "That email is missing its @ — the little swirl is kind of the whole point 🌀").
- Prefer type safety over try-catch: if something can't happen, assert it; if it can, make the type system express it.

### Bloc testing

- Use `HydratedBloc.storage = _FakeStorage()` in setUp; blocs' `fromJson`/`toJson` must handle corrupt data gracefully.
- Test the public interface, not the internals; one test per scenario.
- Prefer domain-logic unit tests over bloc tests (the logic has no side effects).

### Building & deploying

**Local development**
- Web: `flutter run -d chrome` (fastest start, no extra setup).
- Android emulator: `flutter emulators --launch Pixel_7`, then `flutter run -d emulator-5554`.
- iOS: No longer supported locally (macos & ios folders removed).

**Building APKs**
- The GitHub Actions workflow `.github/workflows/build-demo-apk.yml` builds and publishes a release APK on demand.
- Sideload onto a real phone with `adb install build/app/outputs/flutter-apk/app-release.apk`.

**Web build**
- `flutter build web --no-tree-shake-icons` bundles a static site in `build/web/` — serve it anywhere.

## Known constraints & trade-offs

### Serviceability

- No store publishes a serviceability API, so coverage is curated (city mapping) + postal-prefix fallback.
- Users can add stores we don't know about, behind a confirmation (they'll carry no prices, and a note tells them to check manually).
- When the network is down, the app uses the offline postal-prefix heuristic — accurate for metros, a guess elsewhere.

### Cart & checkout

- No platform exposes a pre-fill API or deep-linked add-to-cart endpoints.
- Checkout flow: the app preps a shopping list (with search deep links for each item) + the coupon code + opens the store's site to finish paying.
- On Android/iOS, the chosen store's hidden session is promoted to a visible WebView so the user's cart is already loaded; on other targets, falls back to the external browser.

### Performance & scale

- Prices are looked up linearly for every product in the cart (O(n*m) with m platforms) — fine at demo scale (~109 products × 7 platforms), but a real app would index or paginate.
- Mock data is regenerated deterministically on every app start (not persisted), so coupon expirations reset relative to launch time.

### Accessibility

- The app respects `prefers-reduced-motion`: animations (the wave toggle, vibe celebrations) skip entirely.
- The theme wave toggle is keyboard-focusable with a visible focus ring (replaced the Material Switch to regain this).
- **Not yet screen-reader tested** — no widget tests, so A11y is aspirational, not verified.

## Common tasks

### Add a new platform

1. Add a platform to `mockPlatforms` in [lib/data/mock/mock_platforms.dart](lib/data/mock/mock_platforms.dart) (badge, colors, URLs).
2. Append a multiplier to `_platformMultipliers` in [lib/data/mock/mock_price_offers.dart](lib/data/mock/mock_price_offers.dart) — it's indexed by platform position, so a missing entry is a startup `RangeError` (an assert there catches it first).
3. Add a coupon to `buildMockCoupons()` in [lib/data/mock/mock_coupons.dart](lib/data/mock/mock_coupons.dart) — `catalog_repository_test.dart` asserts every platform has exactly one.
4. Add serviceability (which cities/pincodes) to `_cityPlatformIds` in [lib/domain/location_availability.dart](lib/domain/location_availability.dart).
5. Optionally add `PaymentOffer` entries in [lib/data/mock/mock_payment_offers.dart](lib/data/mock/mock_payment_offers.dart) so the platform joins payment-offer stacking.

### Change the theme palette

Edit [lib/core/theme/app_theme.dart](lib/core/theme/app_theme.dart) — token colors at the top, then `buildAppTheme()` and `buildAppDarkTheme()`. The app automatically re-themes everywhere via `Theme.of(context)` reads.

### Persist new user data

1. Add a field to [lib/data/models/user_profile.dart](lib/data/models/user_profile.dart).
2. Update `toJson()` and `fromJson()` to serialize it.
3. Update the `copyWith()` method.
4. Add a test to verify the round-trip.

### Add a new screen

1. Create `lib/presentation/screens/my_screen/my_screen.dart`.
2. Add a route in `buildAppRouter()` ([lib/core/router/app_router.dart](lib/core/router/app_router.dart)).
3. If it needs state, add a bloc provider in `app.dart` and watch it in the screen.
4. Add a navigation link (usually from a dashboard card or button).

## Testing & validation

**Unit tests** (44 passing):
- Cart math, coupon/payment gating, savings tiers, PIN serviceability, catalog consistency, custom stores.

**Integration test** (screenshot walkthrough):
- `integration_test/walkthrough_test.dart` onboards a user, checks a PIN, shops, opens checkout — capturing README screenshots.
- Requires a running browser with chromedriver: `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/walkthrough_test.dart -d chrome --browser-dimension 430,932`.

**Static analysis**:
- `flutter analyze` runs `flutter_lints` — keep score at zero.

**Manual testing**:
- Web: quickest. Android emulator: better for testing WebView sessions & hidden tabs.

## Debugging notes

### Hidden WebView sessions not opening

- Check `PlatformSessionManager.isSupported` — returns false on web, windows, linux, mac.
- Check the navigation delegate in `_guardedNavigation()` — it blocks non-http(s) schemes.
- Check Android logcat for WebView errors: `adb logcat | grep -i flutter`.

### Cart not syncing to hidden sessions

- `PlatformSessionManager.syncCart()` is called from the CartBloc listener in `app.dart`.
- Check if sessions are actually open: `sessionManager.sessions.isNotEmpty`.
- Check the session state after each cart change in the listener.

### Onboarding not persisting

- Check that `ProfileBloc` is using `HydratedBloc` (it is, via `fromJson`/`toJson`).
- On Android, clear the app's data: Settings → Apps → Compare Grocery → Storage → Clear data.
- On web, clear localStorage manually or use incognito mode.

### Theme toggle stuck

- Check if `MediaQuery.disableAnimationsOf(context)` is true — accessibility setting may be overriding.
- Check that `ThemeModeCubit` is registered in `app.dart` and watched by the MaterialApp.

## Future work

- Encryption-at-rest for hydrated_bloc data.
- Real backend + live pricing API (swap out `CatalogRepository`).
- Screen-reader testing and widget tests.
- Scheduled in-app notifications (order updates).
- Export cart as shareable link.

---

**Last updated**: 2026-07-25  
**Git ref**: `77b2515` (Add editable account page, single-surface store coverage, and vibe celebrations)
