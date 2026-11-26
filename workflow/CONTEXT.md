# Workflow context

## Assignment

Assignment 08: `flutter_run_tracker_app`. The submission deliverable is a GitHub repository link. The app uses Flutter and Supabase and follows the supplied Figma flow.

## Evidence and starting point

- Requirements are in [01-requirements/requirements.md](01-requirements/requirements.md), with sources and verification planned per case.
- The supplied ZIP includes an existing Flutter implementation, tests, a SQL draft, and two run-tracker logo variants. That code predates this workflow; its starting checks will be recorded before changes.
- The supplied ZIP also contains generated Flutter build/cache files and a Chrome profile under `.dart_tool/chrome-device`. Those are local state, not project resources; only reviewed source and image assets are candidates for the repository.
- The Figma file identifies `SplashScreenUi`, `ShowAllRunUi`, `AddRunUi`, `UpdateDeleteRunUi`, table `run_tb`, and bucket `run_bk`. The visible canvas was manually reviewed; the screen hierarchy and controls align with the app, with extra empty-state guidance documented in [verification results](03-verification/results.md). Figma layer/inspect controls still require sign-in.

## Stages

1. [Requirements](01-requirements/CONTEXT.md) define the app flow, data rules, security decisions, and test cases.
2. [Implementation](02-implementation/CONTEXT.md) maps screens to domain and data services, including Supabase setup.
3. [Verification](03-verification/CONTEXT.md) defines local, remote, visual, and build checks; [results](03-verification/results.md) records commands and evidence.

## Evidence rules

- Keep Supabase credentials out of Git. The Flutter client receives only the project URL and publishable key through local `--dart-define-from-file` configuration.
- The Supabase project referenced by the ZIP had anonymous sign-in disabled. The assignment now uses a separate review project with anonymous sign-in enabled. A fresh clone passed the live database and Storage integration test using the committed `supabase.review.json`. Machine-local configuration stays Git-ignored.
- Distinguish what was run locally from remote, device, and visual checks that remain planned or blocked.
