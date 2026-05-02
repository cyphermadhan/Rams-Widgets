import WidgetKit
import UIKit

struct MusicEntry: TimelineEntry {
    let date: Date
    let trackTitle: String
    let trackArtist: String
    let artworkImage: UIImage?
    let isPlaying: Bool

    static var placeholder: MusicEntry {
        MusicEntry(
            date: Date(),
            trackTitle: "Track Title",
            trackArtist: "Artist Name",
            artworkImage: nil,
            isPlaying: false
        )
    }
}
