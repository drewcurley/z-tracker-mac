import AppKit
import SwiftUI
import TrackerCore

/// The id of the single main tracker window (T-097).
let MainWindowID = "z-main"
/// The main window's title — also how AppKit-side code finds it (T-257).
let MainWindowTitle = "Z-Tracker"

/// The id of the detachable "Progress" HUD window (T-035.10).
let ProgressHUDWindowID = "z-progress-hud"

/// The id of the broken-out Timeline window (T-100).
let TimelineWindowID = "z-timeline"

/// The id of the duplicate Timer window (T-101).
let TimerWindowID = "z-timer"

/// The id of the mid-game Settings window (T-091) — the same preference panel as
/// the startup screen, reachable during play via a gear button or ⌘,.
let SettingsWindowID = "z-settings"

/// The id of the broken-out reminder Log window (T-122).
let LogWindowID = "z-log"

/// The id of the hotkey editor window (T-131).
let HotkeyWindowID = "z-hotkeys"

/// The id of the voice-command editor window (T-139).
let VoiceWindowID = "z-voice"

/// The id of the Commentary Mode settings window (T-215) — the race-commentator overlay config.
let CommentaryWindowID = "z-commentary"

/// The id of the broken-out dungeon band (map + blockers + notes) window (T-123).
let DungeonBandWindowID = "z-dungeon-band"

/// The id of the broken-out overworld map window (T-124).
let OverworldWindowID = "z-overworld"
/// The broken-out Spot Summary window (T-199) — remaining locations/secrets, popped out
/// so it can stay up (e.g. on a second monitor) instead of a hover/click popover.
let SpotSummaryWindowID = "z-spot-summary"

/// The id of the Shop & Price tracker breakout window (T-218).
let ShopPricesWindowID = "z-shop-prices"

/// The id of the Drop Rooms reference breakout window (T-219).
let DropRoomsWindowID = "z-drop-rooms"

/// The id of the broadcast **mirror** window (T-178) — a synced full-tracker clone.
let BroadcastWindowID = "z-broadcast"

/// The Settings menu command (⌘,), replacing the default app-settings item so it
/// opens our resizable Settings window instead of a native Settings scene.
private struct OpenSettingsButton: View {
    @Environment(\.openWindow) private var openWindow
    var body: some View {
        Button("Settings…") { openWindow(id: SettingsWindowID) }
            .keyboardShortcut(",", modifiers: .command)
    }
}

/// Forces a regular foreground activation policy (T-019.1). An unbundled
/// SwiftPM executable launches with an accessory/background policy — its windows
/// show and take mouse clicks, but the app never becomes the *key* window, so
/// text fields blink a caret yet keystrokes go to whatever app was active before.
/// Setting `.regular` + activating fixes keyboard focus (needed for Notes now,
/// and hotkeys later) regardless of how the binary is launched.
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Returns `true` if it's OK to quit; set by `ContentView` (T-109). The default
    /// allows quitting until the app has wired in the timer/options.
    @MainActor static var confirmQuit: () -> Bool = { true }
    /// Opens the main tracker window; installed by `ContentView` (T-257). Closing that window
    /// doesn't quit the app, so the Dock icon must be able to bring it back.
    @MainActor static var openMainWindow: () -> Void = {}
    /// The ~60 s autosave of the live run, installed by `ContentView` (T-257). Run from here,
    /// not from the window, so it keeps going while the main window is closed.
    @MainActor static var autosave: () -> Void = {}
    private var autosaveTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        let timer = Timer(timeInterval: 60, repeats: true) { _ in
            MainActor.assumeIsolated { AppDelegate.autosave() }
        }
        RunLoop.main.add(timer, forMode: .common)   // keep ticking while a menu is open
        autosaveTimer = timer
    }

    /// Dock-icon click (T-257): bring the main window back if it was closed or minimized.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        let main = NSApp.windows.first { $0.title == MainWindowTitle && ($0.isVisible || $0.isMiniaturized) }
        switch Self.reopenAction(mainOpen: main != nil, mainMiniaturized: main?.isMiniaturized == true) {
        case .none: break
        case .deminiaturize: main?.deminiaturize(nil)
        case .open: Self.openMainWindow()
        }
        return true
    }

    enum ReopenAction: Equatable { case none, deminiaturize, open }

    /// What a Dock click should do to the main window (T-257): open it if it's closed, restore
    /// it if it's minimized, otherwise nothing. Pure.
    static func reopenAction(mainOpen: Bool, mainMiniaturized: Bool) -> ReopenAction {
        guard mainOpen else { return .open }
        return mainMiniaturized ? .deminiaturize : .none
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        AppDelegate.confirmQuit() ? .terminateNow : .terminateCancel
    }
}

/// Shows the "quit while the timer is running?" confirmation (T-109), returning whether to
/// proceed. Called by the quit gate only when quitting would otherwise skip every prompt
/// (`GameSave.shouldWarnTimerRunning`, T-247).
@MainActor
func confirmQuitWhileTimerRunning() -> Bool {
    let alert = NSAlert()
    alert.messageText = "The run timer is still running."
    alert.informativeText = "Quit anyway? Your run is saved, and you can resume it when you reopen the app."
    alert.addButton(withTitle: "Quit")
    alert.addButton(withTitle: "Cancel")
    return alert.runModal() == .alertFirstButtonReturn
}

@main
struct ZTrackerMacApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = TrackerModel()
    // Reminder settings (volume, per-category voice/visual, preferred voice)
    // persist across launches (T-004.1); other options are session-only for now.
    @State private var options = TrackerOptions.withPersistence()
    /// Which major areas are broken out into their own windows (T-100).
    @State private var breakout = BreakoutWindows()
    /// A separate breakout state for the broadcast mirror (T-178) so it always shows the
    /// full inline layout regardless of what the primary window has popped out.
    @State private var mirrorBreakout = BreakoutWindows()
    /// The run timer (T-035.4), hoisted to app level (T-101) so it can also be
    /// shown in a duplicate window; reset with the app.
    @State private var timer = TrackerTimer()
    /// The reminder controller (toasts + log), hoisted to app level (T-122) so the
    /// broken-out Log window can read the same log the poll loop writes.
    @State private var reminders = ReminderController()
    /// The map-overlay toggles (T-035.2), hoisted to app level (T-124) so the info
    /// icons, the inline overworld, and the broken-out overworld window all share one.
    @State private var overlays = OverworldOverlayState()
    /// The hotkey bindings (T-131), persisted; edited in the hotkey editor window.
    @State private var hotkeys = HotkeyConfig.withPersistence()
    /// The voice-command phrases (T-139), persisted; edited in the voice editor window.
    @State private var voiceConfig = VoiceConfig.withPersistence()
    /// Shared UI focus state (T-133) — the selected dungeon tab (and, later, the
    /// keyboard cursor), so Global hotkeys can drive them.
    @State private var focus = TrackerFocusState()
    /// Sparkle in-place auto-updater (T-211) — drives the "Check for Updates…" command and the
    /// startup update banner's "Update now" action.
    @StateObject private var updater = SparkleUpdaterController()

    var body: some Scene {
        // A single-instance `Window` (not `WindowGroup`) — the tracker is one
        // window (T-097). `WindowGroup` would let macOS spawn multiple full
        // trackers as tabs / new windows (⌘N), which only share the game state and
        // drift on view-local state; that was an unintended default, not a feature.
        Window(MainWindowTitle, id: MainWindowID) {
            ContentView(model: model, options: options, breakout: breakout, timer: timer, reminders: reminders, overlays: overlays, hotkeys: hotkeys, voiceConfig: voiceConfig, focus: focus, onResetApp: resetApp, updater: updater)
        }
        .commands {
            // ⌘, opens the mid-game Settings window (T-091) instead of a native
            // Settings scene, so the same panel is reachable during play.
            CommandGroup(replacing: .appSettings) { OpenSettingsButton() }
            // No "New Window" for a single-window app.
            CommandGroup(replacing: .newItem) {}
            // "Check for Updates…" (T-211) in the app menu, next to About — runs Sparkle's
            // in-place update flow; disabled while a check is already in progress.
            CommandGroup(after: .appInfo) {
                Button("Check for Updates…") { updater.checkForUpdates() }
                    .disabled(!updater.canCheckForUpdates)
            }
        }

        // The mid-game Settings window (T-091): a single, resizable window sharing
        // the same `options` as the tracker — the startup preference panel, live.
        Window("Settings", id: SettingsWindowID) {
            SettingsWindowView(model: model, options: options)
        }
        .defaultSize(width: 460, height: 660)

        // The broken-out Timeline window (T-100) — opened by the timeline section's
        // pop-out button; its appear/disappear drives the inline placeholder.
        Window("Timeline", id: TimelineWindowID) {
            GameTimelineView(timeline: model.timeline)
                .padding(10)
                .frame(minWidth: 360, minHeight: 140)
                // The pop-out control (main or mirror) flags its own window (T-178);
                // closing the shared window brings the section back inline in both.
                .onDisappear { breakout.timelinePoppedOut = false; mirrorBreakout.timelinePoppedOut = false }
        }
        .defaultSize(width: 720, height: 200)

        // The broadcast mirror window (T-178) — a second full tracker over the same
        // shared state, so it stays in sync and is mouse-editable. `isMirror` keeps the
        // hotkey dispatcher / voice / poll loop single-instance on the primary; its own
        // `mirrorBreakout` means it always shows the full inline layout. Titled
        // "Broadcast" (not "Z-Tracker") so the primary's key monitor doesn't fire for
        // keystrokes in this window.
        Window("Broadcast", id: BroadcastWindowID) {
            Group {
                if model.quest != nil {
                    MainTrackerPlaceholderView(model: model, options: options, breakout: mirrorBreakout, timer: timer, reminders: reminders, overlays: overlays, hotkeys: hotkeys, voiceConfig: voiceConfig, focus: focus, onResetApp: resetApp, isMirror: true)
                } else {
                    ContentUnavailableView("No run in progress", systemImage: "tv",
                        description: Text("Start a run in the main window and it will mirror here."))
                }
            }
        }
        .defaultSize(width: 900, height: 950)

        // The hotkey editor window (T-131) — opened from Settings' "Edit hotkeys…".
        Window("Hotkeys", id: HotkeyWindowID) {
            HotkeyEditorView(config: hotkeys)
        }
        .defaultSize(width: 480, height: 620)

        // The voice-command editor window (T-139) — opened from Settings.
        Window("Voice Commands", id: VoiceWindowID) {
            VoiceCommandEditorView(config: voiceConfig)
        }
        .defaultSize(width: 480, height: 620)

        // The Commentary Mode settings window (T-215) — opened from Settings' "Commentary…".
        Window("Commentary", id: CommentaryWindowID) {
            CommentarySettingsView(options: options, commentary: model.commentary)
        }
        .defaultSize(width: 440, height: 440)

        // The broken-out reminder Log window (T-122) — opened by the timeline
        // section's "Log" button; a scrollable list of fired reminders with their
        // run-time and descriptive icons.
        Window("Reminder Log", id: LogWindowID) {
            ReminderLogView(log: reminders.log)
                .frame(minWidth: 320, minHeight: 200)
        }
        .defaultSize(width: 420, height: 460)

        // The broken-out dungeon band (T-123) — the room-map grid + blockers +
        // notes in their own window; its appear/disappear drives the inline
        // placeholder.
        Window("Dungeon", id: DungeonBandWindowID) {
            ScrollView {
                DungeonBandView(model: model, options: options, focus: focus).padding(12)
            }
            .frame(minWidth: 700, minHeight: 400)
            .onDisappear { breakout.dungeonBandPoppedOut = false; mirrorBreakout.dungeonBandPoppedOut = false }
        }
        .defaultSize(width: 1000, height: 700)

        // The broken-out overworld map (T-124) — the full overworld in its own
        // window, sharing the model + overlays so edits and highlights stay in sync.
        Window("Overworld", id: OverworldWindowID) {
            ScrollView {
                OverworldSectionView(model: model, options: options, overlays: overlays,
                                     timer: timer, reminders: reminders, focus: focus).padding(12)
            }
            .frame(minWidth: 640, minHeight: 360)
            .onDisappear { breakout.overworldPoppedOut = false; mirrorBreakout.overworldPoppedOut = false }
        }
        .defaultSize(width: 1100, height: 620)

        // The duplicate Timer window (T-101) — a big stopwatch readout (e.g. for a
        // stream overlay); the main tracker keeps its own timer too.
        // The mouse magnifier (T-255): a live 3× view of the tracker around the pointer, for a
        // small screen where precise targeting is hard to see. Opened by its Settings option.
        Window("Mouse Magnifier", id: MouseMagnifierWindowID) {
            MouseMagnifierView()
                .frame(minWidth: 150, minHeight: 150)
                .persistWindowFrame("MouseMagnifierWindow")
        }
        .defaultSize(width: 500, height: 500)

        Window("Timer", id: TimerWindowID) {
            TimerWindowView(timer: timer)
                .frame(minWidth: 220, minHeight: 90)
        }
        .defaultSize(width: 340, height: 130)

        // The broken-out Spot Summary window (T-199) — remaining unique locations + money
        // secrets, recomputed live from the model so it stays current while it's up.
        Window("Spot Summary", id: SpotSummaryWindowID) {
            SpotSummaryWindowView(model: model, options: options)
                .frame(minWidth: 240, minHeight: 200)
        }
        .defaultSize(width: 320, height: 460)

        // The Shop & Price tracker (T-218) — a standalone breakout, opened from the Info panel's
        // top-row shop icon.
        Window("Shops & Prices", id: ShopPricesWindowID) {
            ShopPriceView(record: model.shopPrices, options: options)
                .frame(minWidth: 360, minHeight: 320)
                .onAppear { model.syncShopPriceSlots() }   // prefill slots from the map on open (T-224)
                .onDisappear { model.showShopPricesWindow = false }
        }
        .defaultSize(width: 460, height: 560)

        // The Drop Rooms reference (T-219) — rooms that never drop in the selected dungeon.
        Window("Drop Rooms", id: DropRoomsWindowID) {
            DropRoomsView(model: model, focus: focus)
                .frame(minWidth: 300, minHeight: 260)
        }
        .defaultSize(width: 440, height: 560)

        // The break-out Progress HUD (T-035.10) — opened on demand by the
        // "Progress" toggle (a secondary WindowGroup doesn't open at launch).
        // Freely resizable; the HUD image stretches to fill (nearest-neighbor).
        WindowGroup(id: ProgressHUDWindowID) {
            ProgressHUDView(model: model)
                .frame(minWidth: 196, minHeight: 158)
                .onDisappear { model.showProgressWindow = false }
        }
        .defaultSize(width: 600, height: 484)
    }

    /// "Reset App" (T-046): discard the whole run and return to the startup /
    /// quest-selection screen, exactly as if the app were relaunched. Replacing
    /// the model with a fresh instance is the robust way to guarantee a clean
    /// slate (no field left un-reset) and tears down the main tracker view — and
    /// with it the run timer. User settings (`options`) are intentionally kept,
    /// like reopening the app on the same machine.
    private func resetApp() {
        // Offer to save the captured render-perf log before discarding the session
        // (T-179.1); canceling the prompt aborts the reset.
        guard PerfLog.confirmSaveOnExit() else { return }
        // Keep the discarded run recoverable (an unfinished one is archived as
        // `ztracker-unfinished-…`) and clear the resume session, so the next launch doesn't
        // offer the run the user just discarded (T-238).
        GameSave.archiveRunForReset(model: model, timer: timer)
        model = TrackerModel()
        // Reset the hoisted timer in place (T-101/T-109) rather than replacing the
        // instance, so the quit-warning closure captured in `ContentView` keeps
        // pointing at the live timer.
        timer.hardReset()
        reminders.log.clear()   // a fresh run starts with an empty log (T-122)
    }
}
