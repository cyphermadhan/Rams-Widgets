import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 6) {
                        Text("RAMS")
                            .font(.system(size: 32, weight: .thin))
                            .tracking(8)
                            .foregroundColor(.ramsCharcoal)

                        Rectangle()
                            .fill(Color.ramsMetal)
                            .frame(height: 0.5)
                            .padding(.horizontal, 32)

                        Text("Widgets for the discerning home screen")
                            .font(.system(size: 13))
                            .foregroundColor(.ramsWarmGrey)
                    }
                    .padding(.top, 48)
                    .padding(.bottom, 40)

                    // Widget cards
                    VStack(spacing: 1) {
                        WidgetCard(
                            title: "Clock",
                            subtitle: "Analog · Braun AB 314",
                            detail: "Time displayed with the clarity of Braun's iconic desk clock. Orange sweep arc, honest hands.",
                            icon: "clock"
                        )

                        Rectangle()
                            .fill(Color.ramsMetal)
                            .frame(height: 0.5)

                        WidgetCard(
                            title: "Music",
                            subtitle: "Now Playing · Interactive",
                            detail: "Album art and track info at a glance. Play, pause, and skip — without leaving your home screen.",
                            icon: "music.note"
                        )

                        Rectangle()
                            .fill(Color.ramsMetal)
                            .frame(height: 0.5)

                        NavigationLink(destination: VolumeControlView()) {
                            WidgetCard(
                                title: "Volume",
                                subtitle: "Braun Dial · Tap to Control",
                                detail: "A precision indicator for your media volume. Tap to open the rotary control.",
                                icon: "speaker.wave.2"
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    // Footer
                    VStack(spacing: 12) {
                        Rectangle()
                            .fill(Color.ramsMetal)
                            .frame(height: 0.5)
                            .padding(.horizontal, 24)

                        Text("Long press your home screen → + → search \u{201C}Rams\u{201D}")
                            .font(.system(size: 11))
                            .foregroundColor(.ramsWarmGrey)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .padding(.vertical, 40)
                }
            }
            .background(Color.ramsIvory.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Widget card row

struct WidgetCard: View {
    let title: String
    let subtitle: String
    let detail: String
    let icon: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .thin))
                .foregroundColor(.ramsOrange)
                .frame(width: 36)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.ramsCharcoal)
                    Spacer()
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.ramsWarmGrey)
                }
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundColor(.ramsWarmGrey)
                    .lineLimit(2)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(Color.ramsIvory)
    }
}
