import WidgetKit
import SwiftUI

@main
struct RamsWidgetsBundle: WidgetBundle {
    var body: some Widget {
        ClockWidget()
        MusicWidget()
        VolumeWidget()
    }
}
