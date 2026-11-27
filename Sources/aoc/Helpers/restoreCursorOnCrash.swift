import Darwin

/// Installs signal handlers that make the terminal cursor visible again before
/// the process dies.
///
/// `Spinner` hides the cursor while it runs. A thrown error is caught and stops
/// the spinner, but a trap (`fatalError`, force-unwrapping `nil`, index out of
/// range, overflow) or Ctrl-C kills the process without unwinding, so the
/// spinner never gets to restore it.
func restoreCursorOnCrash() {
    for sig in [SIGTRAP, SIGILL, SIGABRT, SIGINT, SIGTERM] {
        signal(sig) { sig in
            // Only async-signal-safe calls in here: no `print`, no allocation.
            let showCursor: StaticString = "\u{1B}[?25h"
            _ = write(STDOUT_FILENO, showCursor.utf8Start, showCursor.utf8CodeUnitCount)

            // Hand the signal back to its default behavior so the process still
            // crashes or exits with the usual status and diagnostics.
            signal(sig, SIG_DFL)
            raise(sig)
        }
    }
}
