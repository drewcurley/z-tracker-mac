import Testing
import Foundation

/// T-258 — the release scripts run under `set -o pipefail`, where `cmd | grep -q …` (or `| head`)
/// fails with SIGPIPE (exit 141) whenever grep/head exits on the first match while `cmd` is still
/// writing. That turned a correctly signed app into "hardened runtime flag missing" and stopped
/// the v1.2.13 release. Capture the output first (`grep -q … <<< "$(cmd)"`) instead.
@Suite("Release scripts (T-258)")
struct ReleaseScriptTests {
    private static let root = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    @Test("no early-exiting reader sits at the end of a pipe in the pipefail release scripts",
          arguments: ["scripts/build-app.sh", "scripts/make-dmg.sh"])
    func noSigpipeProneChecks(_ path: String) throws {
        let text = try String(contentsOf: Self.root.appendingPathComponent(path), encoding: .utf8)
        #expect(text.contains("pipefail"))
        let offending = text.split(separator: "\n").filter { line in
            let code = line.trimmingCharacters(in: .whitespaces)
            guard !code.hasPrefix("#") else { return false }
            // `| grep -q` / `| grep -qF` / `| head` after a command that may keep writing.
            return code.range(of: #"\|\s*grep\s+-[A-Za-z]*q"#, options: .regularExpression) != nil
                || code.range(of: #"\|\s*head\b"#, options: .regularExpression) != nil
                    && !code.contains("sed -n")      // a one-line sed result can't outrun head
        }
        #expect(offending.isEmpty, "SIGPIPE-prone pipe under pipefail: \(offending)")
    }

    @Test("the hardened-runtime check passes on codesign-style output with lines after the flag")
    func capturedGrepMatches() throws {
        let script = """
        set -euo pipefail
        out() { printf 'CodeDirectory v=20500 flags=0x10000(runtime)\\n'; for i in $(seq 1 5000); do echo "Authority=line $i"; done; }
        grep -q "flags=.*runtime" <<< "$(out)"
        """
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/bash")
        p.arguments = ["-c", script]
        try p.run()
        p.waitUntilExit()
        #expect(p.terminationStatus == 0)
    }
}
