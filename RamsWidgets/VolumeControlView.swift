import SwiftUI
#if canImport(MediaPlayer)
import MediaPlayer
#endif

/// Full-screen rotary volume control in Braun amplifier style.
/// System volume is set via a hidden `MPVolumeView` (Apple-approved method).
struct VolumeControlView: View {
    @State private var volume: Double = 0.5
    @State private var dragStartVolume: Double = 0.5
    @State private var dragStartAngle: Double = 0.0

    // The knob sweeps 270°: from 135° (bottom-left) to 45° (bottom-right)
    private let minAngle = 135.0
    private let maxAngle = 405.0   // 135 + 270

    private var knobAngle: Double {
        minAngle + volume * 270.0
    }

    var body: some View {
        ZStack {
            Color.ramsIvory.ignoresSafeArea()

            VStack(spacing: 40) {
                // Title
                VStack(spacing: 4) {
                    Text("VOLUME")
                        .font(.system(size: 13, weight: .medium))
                        .tracking(4)
                        .foregroundColor(.ramsWarmGrey)
                }

                // Rotary knob
                ZStack {
                    // Background arc track
                    Circle()
                        .trim(from: 0, to: 0.75)
                        .stroke(Color.ramsMetal.opacity(0.4),
                                style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(135))
                        .frame(width: 200, height: 200)

                    // Volume fill arc
                    Circle()
                        .trim(from: 0, to: volume * 0.75)
                        .stroke(Color.ramsOrange,
                                style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(135))
                        .frame(width: 200, height: 200)
                        .animation(.easeOut(duration: 0.1), value: volume)

                    // Knob body
                    Circle()
                        .fill(Color.white)
                        .frame(width: 160, height: 160)
                        .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 3)

                    // Tick marks (9 positions around the knob)
                    ForEach(0..<10, id: \.self) { i in
                        let deg = 135.0 + Double(i) * 30.0
                        Rectangle()
                            .fill(Color.ramsWarmGrey.opacity(i % 3 == 0 ? 0.9 : 0.4))
                            .frame(width: i % 3 == 0 ? 2 : 1, height: i % 3 == 0 ? 10 : 6)
                            .offset(y: -88)
                            .rotationEffect(.degrees(deg))
                    }

                    // Indicator dot (red/orange dot shows current position)
                    Circle()
                        .fill(Color.ramsOrange)
                        .frame(width: 6, height: 6)
                        .offset(y: -62)
                        .rotationEffect(.degrees(knobAngle))
                        .animation(.easeOut(duration: 0.05), value: knobAngle)

                    // Volume number
                    Text("\(Int(volume * 100))")
                        .font(.system(size: 36, weight: .thin, design: .monospaced))
                        .foregroundColor(.ramsCharcoal)
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            handleDrag(value)
                        }
                        .onEnded { _ in
                            applyVolume()
                        }
                )

                // Scale labels
                HStack {
                    Text("0")
                        .font(.system(size: 11))
                        .foregroundColor(.ramsWarmGrey)
                    Spacer()
                    Text("100")
                        .font(.system(size: 11))
                        .foregroundColor(.ramsWarmGrey)
                }
                .frame(width: 200)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadCurrentVolume() }

        // Hidden MPVolumeView to actually set system volume
        #if canImport(MediaPlayer) && os(iOS)
        HiddenVolumeView(volume: Float(volume))
            .frame(width: 0, height: 0)
            .opacity(0)
        #endif
    }

    private func loadCurrentVolume() {
        volume = Double(SharedDefaults.volumeLevel).clamped(to: 0...1)
    }

    private func handleDrag(_ value: DragGesture.Value) {
        // Circular drag: map vertical movement to volume change
        let delta = -value.translation.height / 200.0
        volume = (dragStartVolume + delta).clamped(to: 0...1)
        SharedDefaults.volumeLevel = Float(volume)
    }

    private func applyVolume() {
        dragStartVolume = volume
    }
}

// MARK: - Double clamping helper

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}

// MARK: - Hidden system volume setter

#if canImport(MediaPlayer) && os(iOS)
import UIKit

struct HiddenVolumeView: UIViewRepresentable {
    let volume: Float

    func makeUIView(context: Context) -> MPVolumeView {
        let view = MPVolumeView()
        view.isHidden = true
        return view
    }

    func updateUIView(_ uiView: MPVolumeView, context: Context) {
        // Adjust via AVAudioSession proxy
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            if let slider = uiView.subviews.compactMap({ $0 as? UISlider }).first {
                slider.value = volume
            }
        }
    }
}
#endif
