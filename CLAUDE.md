# Back in 249 — project notes for Claude Code

Flutter app (Android, iOS, web) for sharing Sudan memories. Firebase project `back-in-249`.
Keep this file factual and free of secrets — the repo is public.

## Commands
- Analyze / test: `flutter analyze lib` and `flutter test` (both must be clean before committing).
- Localization: edit `lib/core/localization/app_en.arb` + `app_ar.arb` (Sudanese Arabic), then `flutter gen-l10n`. Keys with placeholders need an `@key` block.
- Android release APK: `flutter build apk --release --target-platform android-arm64` (~12 min, heavy on RAM — one build at a time).
- Web: `flutter build web --release`, deploy with `firebase deploy --only hosting --project back-in-249`.
- Functions: `cd functions && npm i`, `firebase deploy --only functions`.
- adb lives at `~/Android/Sdk/platform-tools/adb`; Android package id is `com.t2h2soft.back_in_249`.

## Architecture
- `lib/features/<feature>/{pages,widgets,providers,services}`; shared UI in `lib/core/widgets`, data access in `lib/data/repositories` (Firestore + Hive cache + pending-ops queue).
- State: Riverpod 3 (`flutter_riverpod/legacy.dart` StateNotifier). Auth/own profile: `features/auth/providers/user_provider.dart`; follow/block: `features/profile/providers/user_relations_provider.dart`.
- Pushes + share pages are server-side: `functions/index.js` (`sharePage`) and `functions/notifications.js`. The client never sends pushes.
- Hive `PostModel` adapter is hand-maintained (`lib/models/post.g.dart`): adding a field means editing numOfFields/read/write by hand.

## Rules of the road
- Never commit keystores, `key.properties`, service-account JSON or `google-services.json` (gitignored; GitHub secrets hold the CI copies).
- Any state that belongs to a signed-in user must be reset in `UserNotifier.signOut`.
- Firestore/Storage rules live in `firestore.rules` / `storage.rules` and must match what is deployed; changes are tested before deploy.
- UI: respect RTL (use Directional/start-end), 48dp touch targets, WCAG AA contrast, and wrap bottom sheets in `SafeArea`.
- Test data written to production must be clearly named and removed afterwards.
- Per-account Riverpod providers must be added to `resetAccountScopedProviders` (`lib/core/providers/account_reset.dart`).
- Never write `email`/`password` into `users/{uid}` (readable by every signed-in user); Auth holds them.
- New Storage uploads go to `images/<kind>/<uid>/<file>` (rules only let the owner write there).
- Rules tests: `tools/rules-tests/README.md` (needs JDK 21). Run them before any rules deploy.
- Ads: release builds show none unless `--dart-define=ADMOB_NATIVE_ANDROID=...` / `ADMOB_NATIVE_IOS=...` (real native unit ids) are given.

## Release flow
- Push to `ios-testflight` → CI analyze/test + iOS TestFlight upload.
- Tag `vX.Y.Z` (after bumping `version:` in pubspec.yaml) → `.github/workflows/play-release.yml` uploads the AAB to the Play internal track.
- Never move an existing tag; push a new one.
