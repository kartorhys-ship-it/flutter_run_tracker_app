# Requirements context

## Sources

- Assignment 08 brief: Flutter Run Tracker app; submission by GitHub repository link; Supabase is part of the project.
- Figma file: [Project: flutter_run_tracker_app](https://www.figma.com/design/lLp119crNtKqtX4YC00DLw/Project--flutter_run_tracker_app?node-id=0-1&t=hhV5rp79vVYSdbhn-1). Visible layer descriptions identify the splash, all-runs, add, and edit/delete screens, plus `run_tb` and `run_bk`.
- User-supplied `flutter_run_tracker_app.zip`: pre-existing source, app tests, schema draft, and `assets/images/logo.png`, `logo_v2.png` plus matching icon files.
- User-supplied `FLUTTER_PROJECT_WORKFLOW.md`: requirements-first, traceable acceptance cases, TDD for changed behavior, and separate local, remote, visual, and build verification.

## Interpretation

The ZIP's source clarifies fields that are not readable in the public Figma canvas: location (`runWhere`), running companion (`runPerson`), positive integer distance in km (`runDistance`), and optional image (`runImageUrl` in the assignment table schema). These are treated as the initial data contract. No date, duration, pace, or GPS tracking is added because the brief and visible mockup descriptions do not require them.

The ZIP's public table/bucket policies are a draft convenience, not a safe deployment default. The app will use Supabase anonymous sign-in and owner-scoped row/storage policies. This keeps a login screen out of the mockup while preventing unrelated anonymous clients from reading or changing a user's data. The bucket will be private; the assignment's `runImageUrl` column will retain a storage object path and the app will request a short-lived signed URL for display.
