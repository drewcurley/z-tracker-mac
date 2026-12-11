# Review: fix/release-pipefail-grep — final (T-258)

**Status:** PASS — single-operator review (release-blocking script bug).

unanimous-consensus: T-258

## Sign-offs
- [x] Analyst — only the SIGPIPE-prone checks; no change to what is signed or verified.
- [x] Architect — the hardened-runtime and identity gates are kept, now reliable.
- [x] Data — n/a for this change.
- [x] Backend — n/a for this change.
- [x] Frontend / UX — n/a for this change.
- [x] SDET — ReleaseScriptTests; confirmed red on the old scripts, green on the new.
- [x] DevOps — reproduced (exit 141, 8/8) and fixed; the release build is re-run from merged main.
- [x] Review Coordinator — T-258 filed; INDEX updated.
