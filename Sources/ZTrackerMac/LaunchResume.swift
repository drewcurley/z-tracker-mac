import Foundation
import Observation

/// The startup "resume your last run?" check (T-165), held app-wide (T-257). It used to live
/// in the main window's view state, so closing and reopening that window mid-run re-ran the
/// check, offered the minute-old autosave, and could auto-resume it over the live board.
@Observable
@MainActor
final class LaunchResume {
    static let shared = LaunchResume()

    /// Whether this launch has already checked for a session to resume.
    private(set) var checked = false
    /// The autosaved unfinished session offered on launch; drives the resume prompt.
    var pending: GameSave.SaveFile?
    /// Why the last session couldn't be offered (unreadable / crashed on resume) — it was
    /// moved aside, not deleted (T-238/T-241). Shown once as an alert.
    var problem: String?

    /// Run the check the first time only; later calls (a reopened window) do nothing.
    func checkOnce(_ check: () -> GameSave.ResumeCheck = { GameSave.checkLastSession() }) {
        guard !checked else { return }
        checked = true
        switch check() {
        case .none: break
        case .offer(let file): pending = file
        case .problem(let message): problem = message
        }
    }
}
