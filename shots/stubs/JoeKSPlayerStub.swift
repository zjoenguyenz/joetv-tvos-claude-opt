import SwiftUI

// Screenshot-tour stand-in for JoeKSPlayerView.swift (test-only).
// KSPlayer 5.6.2 ships its core as a prebuilt xcframework with
// no tvOS Simulator slice, so the simulator build swaps the
// FFmpeg player for this empty view. The tour never plays a
// torrent; the shipped app still compiles the real file.
struct JoeKSPlayerController: View {
    let candidate: PlayCandidate
    let director: PlayDirector

    var body: some View {
        Color.black
    }
}
