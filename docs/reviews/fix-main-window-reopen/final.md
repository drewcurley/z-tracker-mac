# Review: fix/main-window-reopen — final (T-257)

**Status:** PASS — single-operator review (bug fix; user-directed scope).

unanimous-consensus: T-257

## Sign-offs
- [x] Analyst — the three behaviors the user approved; no other window-lifecycle changes.
- [x] Architect — n/a for this change.
- [x] Data — no save-format change; the autosave writes the same file on the same cadence.
- [x] Backend — resume check and autosave moved out of the window's view state to app level; both re-installed on model replacement like the quit gate.
- [x] Frontend / UX — the Dock icon does what Mac users expect; Window › Z-Tracker still works.
- [x] SDET — MainWindowReopenTests (5); full suite passes.
- [x] DevOps — n/a for this change.
- [x] Review Coordinator — T-257 filed; INDEX + CHANGELOG updated.

## Warnings
- Other window-scoped work (hotkey monitors, the reminder poll) still pauses while the main window is closed; out of scope here.
