# Changelog

All notable changes to **Z-Tracker for macOS**. Newest first. This project follows
[Keep a Changelog](https://keepachangelog.com/) and [Semantic Versioning](https://semver.org/).
Each entry mirrors the notes on its [GitHub Release](https://github.com/drewcurley/z-tracker-mac/releases).

## [1.2.13] — 2026-12-11
### Added
- **Mouse magnifier window** (Settings ▸ "Mouse magnifier window") — a resizable window showing the
  tracker at 3× around your mouse, for small screens.
- **Overworld magnifier.** Hovering the overworld shows the surrounding screens magnified, with
  every cave, bomb, burn, recorder and push spot ringed (Settings ▸ "Show magnifier").
- **Invert button for dungeon maps.** Under the minimap, it swaps every empty room with off-the-map so
  you can paint the map on with a left-drag. **"Left-drag auto-inverts"** (Settings) does this on your
  first left-drag in a dungeon.
- **"Make a note …" voice command.** Say "make a note" (or "take a note") and the rest of what you
  say is added to Notes.
- **45 startup tips** — the Windows tracker's full tip list (Z-Tracker tips reworded for the Mac app).
- **"Disable all" is now a mute switch** that keeps your reminder choices for when you turn it back off.
  Muted reminders still appear (greyed) in the reminder log, and muting silences anything already
  queued.

### Fixed
- **Closing the tracker window no longer strands it.** Clicking the Dock icon brings it back (or
  un-minimizes it). Reopening it no longer offers to "resume your last run" mid-run, which could roll
  the board back to the last autosave, and the autosave keeps running while the window is closed.
- **Dungeon room pickers no longer use the system popover** that could crash the app on recent macOS
  betas; they open in a lightweight panel instead (Esc or a click outside closes it).
- **Switching quest mid-run no longer strands marks.** Marks left on screens that have no spot in the
  new quest are flagged with a red "!" and can be cleared from their right-click menu, and the switch
  dialog offers to clear them. A stranded dungeon no longer counts as found.
- **Hotkeys that did nothing now work.** The click and scroll hotkeys act on the hovered or cursor
  cell. After placing a take-any or wood-sword cave by hotkey, the Take-Any / Take-This keys choose
  what you took (a toast shows them). Door +/− keys step the cursor room's doors. Item hotkeys now
  respect the same heart and ladder requirements as voice and the picker.
- **"Warn when quitting while the timer is running" works again.** With "Auto-save and quit" on, it
  asks before closing while the timer runs; otherwise the save prompt now mentions the running timer.
- **Settings and feedback that only half worked now work fully.** The Recorder/PB/Boomstick reminder
  toggle now covers the recorder and power-bracelet reminders (off by default, as in the Windows app).
  The click confirmation sound now plays for item boxes, blockers and every map edit. Routing follows
  Mirror Overworld. Voice only plays its success sound when a command actually did something (✗
  otherwise), and microphone problems are shown instead of silently doing nothing.
- **Your run's save is much harder to lose.** Quitting while the "resume your last run?" prompt is
  up, after choosing "Not now", or via "Update now" no longer deletes the saved run. Starting a new
  run after "Not now" keeps the old one as a loadable `ztracker-unfinished-…` file instead of
  overwriting it. Reset App followed by Quit no longer saves the discarded run, and a discarded
  unfinished run is kept as a loadable file.
- **Timer restores exactly what you left.** The "real time" reopen mode now adds only the time the
  app was closed while the run was going — never your pauses. A run saved while paused reopens
  paused, and the lap timer is saved too. Sessions more than six hours old wait for you to choose
  instead of auto-resuming.
- **Accidental resets are one click to undo.** The groundhog-reset hotkey (Shift+Space by default)
  and button now save a copy of your run first (`ztracker-pre-groundhog-…`), and the "Inventory
  reset" toast offers **Undo** for 10 seconds — restoring items, triforces and the lap without
  re-announcing reminders.
- **Chatter can't end your run.** Voice only marks Zelda rescued / Ganon defeated on a deliberate
  phrase like "rescued Zelda" or "beat Ganon" — not "I have to go save Zelda".
- **Damaged saves load safely.** A corrupt or unreadable autosave is set aside (kept, not deleted)
  with an explanation instead of crashing the app, and the app won't keep re-trying a resume that
  crashed it. Load now tells you why a file couldn't be opened.
- The finish time in Notes now reflects your real finish even after an accidental Zelda toggle, and
  a crash after finishing no longer offers to resume the unfinished run.

### Changed
- **Smoother and lighter while streaming.** Moving the mouse across the overworld no longer redraws
  the whole map on every tile, the "breathing" highlight no longer runs a separate animation clock
  per highlighted tile, map art is no longer re-cut on every redraw, and the timeline stops forcing
  a full window refresh every second — so the tracker uses noticeably less CPU next to your emulator
  and OBS.
- **Update prompts now show what's new.** The in-app update dialog lists the new version's changes,
  with a link to the full history if you've skipped a few versions.
### Security
- **Voice transcripts are no longer written to disk.** The voice-control diagnostic log is now off
  unless explicitly enabled, and when on it's private to your user account.

## [1.2.12] — 2026-09-30
### Added
- **Change the overworld quest mid-run.** If you picked the wrong quest at the start (say "First"
  when the ROM was really "Mixed — First"), the in-run Settings window now has an "Overworld quest"
  picker. Switching asks for confirmation and re-derives the map art, valid spots, and secret counts
  on the fly — your markings are kept.
### Fixed
- **Voice "set white sword item" no longer claims you have it when you can't.** Setting the
  white-sword (or coast) item by voice now follows the same reachability gate as clicking it — below
  the heart/ladder requirement it records *what* the item is without marking it collected.

## [1.2.11] — 2026-09-30
### Fixed
- **Custom-map overworld spot counting.** On an imported custom map the tracker was still counting
  and highlighting the *base* map's spots. Now "OW spots left" is the chosen quest's spot total
  (73 first-quest, 80 second-quest) minus what you've marked, and a new **"undiscovered"** number
  shows how many screens are still under fog (spots-left can never exceed it). The INFO
  "available spots" highlight, which only made sense for a vanilla layout, is turned off on custom
  maps. (Vanilla maps are unchanged.)

## [1.2.10] — 2026-09-25
### Added
- **Per-runner Spot Summary in commentary mode.** With commentary mode on, the Spot Summary (popover
  and its own window) splits into two columns — one per runner, each headed by the runner's name and
  color — so you can see at a glance how many of each spot type each runner has been shown. The
  breakout window shows the columns side by side when there's room and stacks them when it's narrow.
  With commentary mode off, it's the same single summary as before.

## [1.2.9] — 2026-09-22
### Fixed
- **No more false "Triforce and Go."** The tracker no longer tells you you're Triforce-and-Go when
  level 9 is actually unreachable — e.g. all 8 triforces in hand, but level 9 still hidden under a
  power-bracelet (or other item-blocked) spot and no overworld spot you can currently uncover.

## [1.2.8] — 2026-09-14
### Added
- **Zoom in, too.** The "Tracker zoom" setting now offers **110%** and **120%** for larger displays,
  alongside the existing 100–60% levels.

## [1.2.7] — 2026-09-14
### Added
- **Responsive low-resolution layout** — for playing with the game and tracker side by side on a
  single 1080p monitor. As the window narrows, the dungeon map auto-scales (100% → 80% at ≤ 975 wide
  → 60% at ≤ 850), and the Flags and Info panels collapse to slim tap-to-expand chips (Info at
  ≤ 1035, Flags at ≤ 900) instead of wrapping down and pushing the maps below the fold. Below 1100
  wide, the item/dungeon buttons and the Blockers boxes shrink slightly to buy room. A new **"Show
  Flags panel"** setting mirrors the existing "Show Info panel" toggle.
- **Universal "Tracker zoom"** setting (100 / 90 / 80 / 70 / 60%, on the welcome and in-app settings)
  — scales the whole tracker to fit a smaller screen. It works like a browser zoom: zooming out frees
  horizontal room too, so the panels stay expanded and buttons full-size longer. The broadcast/mirror
  window always renders full-size.

## [1.2.6] — 2026-09-08
### Added
- **GitHub Sponsors plug.** A quiet "Sponsor Z-Tracker on GitHub" link at the bottom of the
  startup/settings screen, plus a dismissible thank-you after you finish a run — shown at most once a
  week, with a "don't show again" opt-out, and never on the broadcast/mirror window.

## [1.2.5] — 2026-09-08
### Added
- **Armos smarts.** The Armos item can now only be marked on its five real screens (Grave, Lost
  Hills, Death, North Forest, East Forest Armos) — every other screen refuses it in the menu,
  graphical chooser, hotkeys, and voice. Once the other four are ruled out, the fifth is
  auto-marked and you get a spoken/on-screen "**[Location] has your item**" alert. (Custom maps are
  unaffected — armos stays markable anywhere there.)
- **Standalone-heart shop item** — a shop can now stock a plain recovery heart (a 9th shop item),
  markable everywhere shop items are and recognized on spoiler import.
- **Three items per shop** — a shop tile now holds up to three items (was two).
- **Shop & Price panel syncs with the map** — marking shops fills the panel's four slots
  automatically, each slot following its shop (edit a shop's items on the map and its slot updates).
  Shops merge into one slot only when their item sets are **equal**, so the game's four shop types
  stay distinct while duplicate instances don't pile up. Prices you type are always preserved.

## [1.2.4] — 2026-08-28
### Fixed
- The dungeon room, monster, and floor-drop choosers and the overworld enemy chooser now show a
  **live header label** naming whatever option you hover — matching the graphical tile chooser.
- The room chooser now spells it **Ganon** (was "Gannon").

## [1.2.3] — 2026-08-27
### Added
- **Drop Rooms** window (button in the Info area, between Hint Decoder and Settings): shows the room
  layouts that never hold a floor drop in the dungeon selected on the Dungeon Map tab, updating live.
### Changed
- Hint Decoder: the **"Other hints"** title now toggles the section, not just the chevron.

## [1.2.2] — 2026-08-27
### Added
- **Shop & Price tracker** breakout window: 4 shops × 3 staple slots (left-or-right-click picker,
  graphical or menu per your chooser setting), two potion prices, a bomb-upgrade price, and the six
  paid hints with a "collected" check. Saved with the game.
- The Info overlay-icon row is now four wide; a **cart** icon opens the shop window and the
  **Commentary** toggle moved there as a checkered-flag icon (no extra vertical space).
### Changed
- The **bomb-upgrade icon** is now the real bomb sprite with a green "+", everywhere it appears
  (swordless seeds and the shop window), replacing the old low-res glyph.

## [1.2.1] — 2026-08-27
### Added
- **"Bomb Droppers"** overworld enemy marker — a generic bomb icon for any screen whose enemies drop
  bombs. Available from the graphical enemy picker and the right-click enemies menu.

## [1.2.0] — 2026-08-27
### Added
- **Commentary Mode** — a commentator-only overlay tracking which of two runners has seen each
  element across five surfaces (overworld tiles, dungeon item boxes, the item grid, room maps, and
  blockers). ⌥-click = Runner 1, ⌥-right-click = Runner 2; corner-pip or edge-border encoding;
  per-session runner names and colors; never shown on the stream layout.
### Changed
- The **Spot Summary** breakout window now scales as you resize it, and its icons use the current
  game sprites (matching the overworld map).
- The dungeon-map room "circle"/brightness (and door "yellow") moved from ⌥ to **⌘-click / ⌘-drag**,
  so ⌥ is the Commentary key everywhere.

## [1.1.2] — 2026-08-27
### Changed
- Smarter defaults for gated items: the coast item stays untaken until you have the **ladder**; the
  White Sword item defaults untaken below **4 hearts**; the Magical Sword can't be marked held below
  **10 hearts**. Above the minimums, your clicks are trusted as before.

## [1.1.1] — 2026-08-25
### Changed
- **Now notarized by Apple** — no more right-click → Open or "Open Anyway" on first launch.
- Sword caves use the real game sword sprites on the overworld (the last of the placeholder icons).
### Notes
- One-time manual install for anyone on v1.0.0 / v1.1.0: those were self-signed, and the updater
  won't swap an app for one signed by a different identity. Auto-update works automatically from
  v1.1.1 onward.

## [1.1.0] — 2026-08-25
### Added
- **Heart Shuffle is 3-way** (Off → Intra → Full). Intra-dungeon shuffle deduces the heart: once a
  dungeon's other items are identified, the heart auto-appears (dimmed, untaken) in the remaining slot.
- **Unwanted items** show a large X across the whole box, with a setting to switch back to the small
  corner X.
### Changed
- Shops drop the orange background — item sprites fill the tile with a drop-shadow (the chooser too).
- Bigger location-hint chips and triforce markers.
- Marking a White/Magical-Sword cave auto-fills its location hint to that region.

## [1.0.0] — 2026-08-24
### Added
- **In-app auto-update** (Sparkle): **Check for Updates…** downloads, verifies (EdDSA-signed),
  replaces, and relaunches in place.
### Notes
- One-time manual install: older copies don't have the updater yet. From v1.0.0 onward, updates are
  one click.

## [0.9.2] — 2026-08-23
### Fixed
- The run **timeline always fills the window** now — a short/new run uses the full pane width instead
  of sitting in a corner.

## [0.9.1] — 2026-08-23
### Fixed
- The run **timeline fits the whole run**: long games no longer drew off the right edge. The minute
  axis grows its step as the game lengthens, icons stack instead of overlapping, and it rescales live
  on resize. (Display-only; no data was ever lost.)

## [0.9.0] — 2026-08-21
### Added
- **Shop per-item hiding**: owned items drop from a combo shop; an all-owned shop dims out and
  reveals on hover (consumables stay visible).
- **Confirmation sounds** (Settings): a voice chime on a recognized command and an input tick on
  mouse/keyboard edits, each with its own volume.
- **Tile-change animation** (Settings) and an **"Auto-save and quit"** option.
### Changed
- The dungeon location-hint picker updates its label as you hover each zone; settings save immediately.

## [0.8.4] — 2026-08-20
### Added
- Left-click F16 (the coast screen) opens the coast-item picker directly.
- Graphical tile chooser: a live hover label, and it's on by default for new installs.

## [0.8.3] — 2026-08-18
### Fixed
- **Crash on launch on macOS 15 (Sequoia)**, both architectures — resources now load by direct file
  path instead of the `Bundle.module` API that Sequoia rejected. (Supersedes v0.8.0–v0.8.2.)

## [0.8.2] — 2026-08-18 — superseded
### Fixed
- An attempt at the Sequoia launch crash (resource-bundle `Info.plist`); did not fully cover it —
  use v0.8.3.

## [0.8.1] — 2026-08-18
### Added
- A **dedicated native Intel build** alongside Apple Silicon; the Spot Summary pop-out window and
  in-menu hotkey hints.

## [0.8.0] — 2026-08-18
- First tester build: overworld + dungeon tracking, item/hint/blocker tracking, audio + visual
  reminders, voice control, a run timer with crash-recovery resume, save/load + autosave, spoiler-log
  import, custom-map fog-of-war, Dark/Light/OS themes, rebindable hotkeys with in-menu hints, and a
  broadcast mirror window for streaming.

[1.2.6]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.2.6
[1.2.5]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.2.5
[1.2.4]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.2.4
[1.2.3]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.2.3
[1.2.2]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.2.2
[1.2.1]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.2.1
[1.2.0]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.2.0
[1.1.2]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.1.2
[1.1.1]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.1.1
[1.1.0]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.1.0
[1.0.0]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v1.0.0
[0.9.2]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.9.2
[0.9.1]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.9.1
[0.9.0]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.9.0
[0.8.4]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.8.4
[0.8.3]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.8.3
[0.8.2]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.8.2
[0.8.1]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.8.1
[0.8.0]: https://github.com/drewcurley/z-tracker-mac/releases/tag/v0.8.0
