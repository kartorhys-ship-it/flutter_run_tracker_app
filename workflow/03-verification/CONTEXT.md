# Verification plan

Separate evidence by environment:

- **Local Dart/Flutter:** focused TDD tests, full test suite, analyzer, and Android/Web builds.
- **Supabase integration:** opt-in only, against a disposable test project with anonymous sign-in enabled and the checked-in schema applied. Tests create uniquely named rows and clean them up.
- **Visual/device:** launch from splash, compare list/add/edit/delete screens with the Figma iPhone frames, exercise camera/gallery on a device, then check a compact viewport.
- **Submission:** inspect Git status for local configuration and generated caches, confirm the GitHub default branch and latest commit, and verify the README is accessible at the repository link.

Use `workflow/03-verification/results.md` as the evidence log. Do not mark a planned remote, camera, visual, or iOS check as passed without actually running it.
