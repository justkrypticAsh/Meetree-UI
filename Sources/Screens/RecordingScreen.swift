import SwiftUI

struct RecordingScreen: View {
    @Environment(MeetreeStore.self) private var store

    var body: some View {
        ZStack {
            AmbientCanvas()

            VStack(spacing: 0) {
                Spacer()

                // Attentive listening bot when recording; hands-folded bot when paused
                MeetreeSpeakingBotView(
                    isPaused: store.isRecordingPaused,
                    size: 152
                )
                .padding(.bottom, 12)

                // Status badge
                HStack(spacing: 6) {
                    Circle()
                        .fill(store.isRecordingPaused ? EaseTokens.amber : EaseTokens.red)
                        .frame(width: 8, height: 8)
                    Text(store.isRecordingPaused ? "Paused" : "Recording")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(store.isRecordingPaused ? EaseTokens.amber : EaseTokens.red)
                }
                .frame(minWidth: 96)
                .frame(height: 26)
                .padding(.horizontal, 12)
                .background(store.isRecordingPaused ? EaseTokens.amberSoft : EaseTokens.redSoft)
                .clipShape(Capsule())
                .padding(.bottom, 12)

                Text(store.recordingTitle)
                    .font(.title2.weight(.heavy))
                    .tracking(-0.6)
                    .foregroundStyle(EaseTokens.ink)
                    .padding(.bottom, 6)

                Text(store.formatTime(store.recordingSeconds))
                    .font(.system(size: 54, weight: .heavy).monospacedDigit())
                    .foregroundStyle(EaseTokens.ink)

                // Wave-Optics Multi-Harmonic Sinusoidal Waveform
                WaveOpticsWaveformView(isPaused: store.isRecordingPaused)
                    .frame(height: 82)
                    .padding(.top, 22)
                    .padding(.bottom, 22)

                if !store.recordingBookmarks.isEmpty {
                    VStack(spacing: 6) {
                        ForEach(store.recordingBookmarks.prefix(2), id: \.self) { mark in
                            Label(mark, systemImage: "bookmark.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(EaseTokens.coralDeep)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(EaseTokens.coralSoft)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.bottom, 16)
                }

                // Controls: Pause • Bookmark • Stop
                HStack(spacing: 22) {
                    Button {
                        store.isRecordingPaused.toggle()
                        store.hapticTrigger += 1
                    } label: {
                        Image(systemName: store.isRecordingPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(EaseTokens.ink)
                            .frame(width: 62, height: 62)
                            .glassEffect(.regular.interactive(), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(store.isRecordingPaused ? "Resume recording" : "Pause recording")

                    Button {
                        store.addRecordingBookmark()
                    } label: {
                        Image(systemName: "bookmark.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(EaseTokens.coralDeep)
                            .frame(width: 56, height: 56)
                            .background(EaseTokens.coralSoft)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Bookmark key moment")

                    Button {
                        store.stopRecording()
                    } label: {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 66, height: 66)
                            .background(Color(hex: 0xEF4444))
                            .clipShape(Circle())
                            .shadow(color: Color(hex: 0xEF4444, alpha: 0.28), radius: 14, x: 0, y: 8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Stop recording")
                }

                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .navigationTitle("Recording")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct WaveOpticsWaveformView: View {
    let isPaused: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: isPaused)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let midY = size.height / 2
                let amplitudeBase: CGFloat = isPaused ? 2.5 : size.height * 0.34

                drawWave(
                    context: context,
                    size: size,
                    midY: midY,
                    phase: t * 3.8,
                    frequency: 2.2,
                    amplitude: amplitudeBase * 0.65,
                    color: EaseTokens.lilacDeep.opacity(isPaused ? 0.25 : 0.45),
                    lineWidth: 2.0
                )

                drawWave(
                    context: context,
                    size: size,
                    midY: midY,
                    phase: -t * 4.6 + 1.1,
                    frequency: 3.1,
                    amplitude: amplitudeBase * 0.85,
                    color: EaseTokens.coral.opacity(isPaused ? 0.35 : 0.85),
                    lineWidth: 2.6
                )

                drawWave(
                    context: context,
                    size: size,
                    midY: midY,
                    phase: t * 5.4 + 2.3,
                    frequency: 1.7,
                    amplitude: amplitudeBase * 0.50,
                    color: EaseTokens.ink.opacity(isPaused ? 0.25 : 0.75),
                    lineWidth: 1.8
                )
            }
        }
    }

    private func drawWave(
        context: GraphicsContext,
        size: CGSize,
        midY: CGFloat,
        phase: Double,
        frequency: Double,
        amplitude: CGFloat,
        color: Color,
        lineWidth: CGFloat
    ) {
        var path = Path()
        let step: CGFloat = 2
        var x: CGFloat = 0
        while x <= size.width {
            let norm = Double(x / size.width)
            // Taper ends cleanly to 0 like wave-optics standing envelope
            let envelope = sin(norm * .pi)
            let angle = norm * .pi * 2 * frequency + phase
            let y = midY + CGFloat(sin(angle) * envelope) * amplitude
            if x == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
            x += step
        }
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
    }
}

#Preview {
    let store = MeetreeStore()
    store.recordingTitle = "Frontend Staging Walkthrough"
    store.recordingSeconds = 84
    return NavigationStack {
        RecordingScreen()
            .environment(store)
    }
}
