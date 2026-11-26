# Implementation context

## Starting point

The clean Flutter platform scaffold was generated with Flutter 3.47.0 and committed with the workflow records as `7087d65`. The supplied ZIP's `lib/`, `test/`, `assets/`, and `supabase/schema.sql` are now integrated as the starter implementation. Before changing feature behavior, dependency resolution and analysis passed; 12 starter tests passed and 2 live Supabase tests skipped because no local configuration was supplied.

## Implemented parts

- App entry point: initialize Flutter; when both Supabase build values exist, initialize Supabase and restore or create an anonymous session; otherwise inject `MemoryRunService`.
- Splash and list screens: show the supplied run logo, list newest-first records, support pull-to-refresh, loading/error/empty states, and navigate to add/edit screens.
- Add/edit forms: validate the required fields, preview an optional camera/gallery image, disable duplicate submissions, retain the form on write failure, and confirm deletion.
- Run model: map assignment columns (`runWhere`, `runPerson`, `runDistance`, `runImageUrl`) to typed Dart values. The private storage object path is persisted in `runImageUrl`; a fresh signed URL is derived for display and is never persisted.
- Repository boundary: keep screens dependent on the `RunService` contract. The memory implementation supports offline/demo and widget tests; the Supabase implementation handles CRUD, signed URLs, upload rollback, and post-write cleanup.
- Supabase SQL: create `run_tb`, enable owner-scoped RLS, create a private `run_bk` bucket, and scope storage policies to the authenticated user's UUID folder. The client contains no service-role key.

## Supabase image lifecycle

1. Upload a selected image under `<auth.uid()>/<unique-name>`.
2. Insert or update the row with that object path. If the database write fails, attempt to remove the newly uploaded object and keep the form open.
3. After a successful replacement update, remove the old object. Cleanup failures are reported as incomplete cleanup and logged with enough context for operator follow-up.
4. For record deletion, delete the row first and then remove its image. Supabase does not offer a single transaction spanning Postgres and Storage; if storage removal fails after row deletion, the row stays deleted and the object may need manual cleanup.

## Local configuration

Use an untracked `supabase.local.json` containing only `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`, passed with `--dart-define-from-file=supabase.local.json`. Never put a service-role/secret key in a Flutter client or Git. Enable anonymous sign-in in Supabase Auth before running the remote app.

## Remaining external validation

- The visible Figma canvas was manually compared with the app. The app matches the navy/pale-pink theme, logo, list cards, forms, and action colors. The app adds empty-state helper text that is not in the mockup. Figma layer/inspect controls remain gated behind sign-in.
- A publishable Supabase URL/key was supplied in the ZIP and copied into the Git-ignored local config. Auth health responds successfully, but the app currently falls back after startup auth; anonymous sign-in may be disabled or rejected. RLS/Storage policies and CRUD need verification against a disposable project, so the opt-in integration test remains skipped.
- Android debug APK and Web builds pass. iOS was not built because this host is Windows and iOS builds require macOS/Xcode.
