# Acceptance criteria

Source keys: **Brief** = Assignment 08 request; **Figma** = supplied Figma file and its visible layer descriptions; **ZIP** = user-supplied `flutter_run_tracker_app.zip`; **Decision** = an implementation choice made to make the Supabase flow safe and usable.

| ID | Action or input | Expected result | Source | Verification |
| --- | --- | --- | --- | --- |
| RT-01 | Launch the app | A splash screen appears, then opens the all-runs screen | Figma (`SplashScreenUi`, `ShowAllRunUi`) | Widget test with controlled timer or pump duration; manual visual check |
| RT-02 | Load a list with no records | A clear empty state is shown and the add action remains available | Figma (empty database state); ZIP | Widget test |
| RT-03 | Load existing records | Each run shows its location, distance, and photo or logo fallback; tapping a card opens edit/delete | Figma (`ShowAllRunUi`); ZIP model and screens | Widget test |
| RT-04 | Submit an add form with location, companion, and a positive whole-number distance | One run is saved, the list refreshes, and success feedback appears | Figma (`AddRunUi`); ZIP; inferred required fields from starter form | Widget test with an in-memory repository |
| RT-05 | Submit blank text fields, a blank distance, zero, or non-integer distance | Field-level validation appears; no record is written | Figma says validate before save; ZIP validation | Widget tests at invalid and valid boundaries |
| RT-06 | Add a run without a photo or cancel image selection | Photo remains optional; canceling the form discards all entered values | Figma (`AddRunUi`); ZIP | Widget test; camera/gallery behavior is a manual device check |
| RT-07 | Choose an image and save a valid run | The image is previewed, uploaded to `run_bk`, and linked from the saved `run_tb` row | Figma (`run_tb`, `run_bk`, optional photo); ZIP | Repository unit tests where possible; optional Supabase integration test; device check |
| RT-08 | Edit a saved run and save valid changes | All editable fields update; if a replacement photo is chosen, the new object is linked and the old object is removed after the row update succeeds | Figma (`UpdateDeleteRunUi`); ZIP | Widget test; optional Supabase integration test |
| RT-09 | Request deletion, cancel, then confirm | Cancel leaves the run untouched; confirmation deletes the row and attempts to remove its image | Figma (`UpdateDeleteRunUi`); ZIP | Widget test; optional Supabase integration test |
| RT-10 | A load or write fails | The user sees an error and can retry; unsaved form values remain available | Figma flow; ZIP starter behavior | Widget tests with a failing fake repository |
| RT-11 | Configure Supabase and start the app | The client signs in anonymously once, reads only the current user's `run_tb` rows, and uses a private `run_bk` object path scoped to that user | Brief (Supabase); Decision | SQL review plus optional integration test against a disposable project |
| RT-12 | Start without Supabase configuration | The app uses an in-memory demo repository and labels that records are temporary | Decision, based on missing project credentials | Widget test and manual launch |
| RT-13 | Compare target screen to Figma and exercise a compact viewport | Text, hierarchy, images, controls, and scrolling remain usable at the reference iPhone frame and at a small-screen size | Figma frames include iPhone 14 Pro Max and iPhone 16 Pro Max | Manual comparison and small-screen widget/device check |

## Data rules and assumptions

- `runWhere`: required, trimmed non-empty text for the run location.
- `runPerson`: required, trimmed non-empty text for who joined; “วิ่งคนเดียว” is valid text.
- `runDistance`: required positive integer kilometres. Decimal distance is rejected because the starter schema uses `int4` and the starter UI only accepts digits.
- A photo is optional. Picking no image does not block save. A failed upload must not create a database row without its intended image; if row creation fails after upload, remove the new object as rollback.
- List records newest first using `created_at`. Edits must not fabricate a new `created_at`.
- Deleting the row and deleting an object cannot be one Supabase transaction. Delete the row first, then remove the object; surface/log cleanup failure for manual cleanup rather than claiming storage deletion succeeded.
- The anonymous session is device-scoped. Reinstalling the app can create a new anonymous identity; account recovery is out of scope because the assignment has no login/account screen.
- The visible empty-database mockup keeps the branded header and add button but leaves the list area blank. The implementation adds brief empty-state guidance as a small usability enhancement.
