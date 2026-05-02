import Foundation

/// Shared UserDefaults suite for App Group data passing between
/// the main app and the widget extension.
enum SharedDefaults {
    static let suiteName = "group.madhans.world.RamsWidgets"

    static var store: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    enum Keys {
        static let trackTitle  = "trackTitle"
        static let trackArtist = "trackArtist"
        static let artworkData = "artworkData"   // PNG-encoded Data
        static let isPlaying   = "isPlaying"
        static let volumeLevel = "volumeLevel"   // Float 0–1
    }

    // MARK: - Music helpers

    static var trackTitle: String {
        get { store.string(forKey: Keys.trackTitle) ?? "Not Playing" }
        set { store.set(newValue, forKey: Keys.trackTitle) }
    }

    static var trackArtist: String {
        get { store.string(forKey: Keys.trackArtist) ?? "" }
        set { store.set(newValue, forKey: Keys.trackArtist) }
    }

    static var artworkData: Data? {
        get { store.data(forKey: Keys.artworkData) }
        set { store.set(newValue, forKey: Keys.artworkData) }
    }

    static var isPlaying: Bool {
        get { store.bool(forKey: Keys.isPlaying) }
        set { store.set(newValue, forKey: Keys.isPlaying) }
    }

    // MARK: - Volume helpers

    static var volumeLevel: Float {
        get { store.float(forKey: Keys.volumeLevel) }
        set { store.set(newValue, forKey: Keys.volumeLevel) }
    }
}
