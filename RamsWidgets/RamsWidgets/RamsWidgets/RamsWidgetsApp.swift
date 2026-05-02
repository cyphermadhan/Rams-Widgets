import SwiftUI
#if canImport(MediaPlayer)
import MediaPlayer
import WidgetKit
#endif

@main
struct RamsWidgetsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear { startObservingNowPlaying() }
        }
    }

    /// Register for now-playing changes and push data into the shared App Group.
    private func startObservingNowPlaying() {
        #if canImport(MediaPlayer) && os(iOS)
        let player = MPMusicPlayerController.systemMusicPlayer
        player.beginGeneratingPlaybackNotifications()

        NotificationCenter.default.addObserver(
            forName: .MPMusicPlayerControllerNowPlayingItemDidChange,
            object: player,
            queue: .main
        ) { _ in
            updateSharedMusicState(player: player)
        }

        NotificationCenter.default.addObserver(
            forName: .MPMusicPlayerControllerPlaybackStateDidChange,
            object: player,
            queue: .main
        ) { _ in
            updateSharedMusicState(player: player)
        }
        #endif
    }

    #if canImport(MediaPlayer) && os(iOS)
    private func updateSharedMusicState(player: MPMusicPlayerController) {
        let item = player.nowPlayingItem
        SharedDefaults.trackTitle  = item?.title ?? "Not Playing"
        SharedDefaults.trackArtist = item?.artist ?? ""
        SharedDefaults.isPlaying   = player.playbackState == .playing
        if let artwork = item?.artwork,
           let img = artwork.image(at: CGSize(width: 200, height: 200)),
           let data = img.pngData() {
            SharedDefaults.artworkData = data
        } else {
            SharedDefaults.artworkData = nil
        }
        WidgetCenter.shared.reloadTimelines(ofKind: "MusicWidget")
    }
    #endif
}
