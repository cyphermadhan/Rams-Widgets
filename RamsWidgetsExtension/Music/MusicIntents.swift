import AppIntents
#if canImport(MediaPlayer)
import MediaPlayer
#endif

/// Toggle play/pause on the system music player.
struct PlayPauseIntent: AppIntent {
    static var title: LocalizedStringResource = "Play / Pause"

    func perform() async throws -> some IntentResult {
        #if canImport(MediaPlayer) && os(iOS)
        let player = MPMusicPlayerController.systemMusicPlayer
        if player.playbackState == .playing {
            player.pause()
        } else {
            player.play()
        }
        #endif
        return .result()
    }
}

/// Skip to the next track.
struct SkipNextIntent: AppIntent {
    static var title: LocalizedStringResource = "Skip to Next"

    func perform() async throws -> some IntentResult {
        #if canImport(MediaPlayer) && os(iOS)
        MPMusicPlayerController.systemMusicPlayer.skipToNextItem()
        #endif
        return .result()
    }
}

/// Skip to the previous track.
struct SkipPrevIntent: AppIntent {
    static var title: LocalizedStringResource = "Skip to Previous"

    func perform() async throws -> some IntentResult {
        #if canImport(MediaPlayer) && os(iOS)
        MPMusicPlayerController.systemMusicPlayer.skipToPreviousItem()
        #endif
        return .result()
    }
}
