import SwiftUI

struct AnalyzingScreen: View {
    @Environment(MeetreeStore.self) private var store
    let meetingId: String

    @State private var currentStage = 0
    @State private var progress: Double = 0.15

    private let stages = [
        "Transcribing audio…",
        "Identifying speakers & timestamps…",
        "Generating Minutes of Meeting…"
    ]

    var body: some View {
        ZStack {
            AmbientCanvas()

            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    Circle()
                        .stroke(EaseTokens.surfaceMuted, lineWidth: 8)
                        .frame(width: 156, height: 156)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            EaseTokens.coralBentoGradient,
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 156, height: 156)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.55), value: progress)

                    MeetreeAnalyzingBotView(progress: progress, size: 126)
                }

                VStack(spacing: 8) {
                    Text("Analyzing Recording")
                        .font(.title2.weight(.heavy))
                        .tracking(-0.5)
                        .foregroundStyle(EaseTokens.ink)

                    Text(stages[min(currentStage, stages.count - 1)])
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(EaseTokens.inkSecondary)
                        .contentTransition(.numericText())
                }

                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(stages.enumerated()), id: \.offset) { idx, label in
                        HStack(spacing: 10) {
                            Image(systemName: idx < currentStage ? "checkmark.circle.fill" : (idx == currentStage ? "circle.dotted" : "circle"))
                                .font(.body.weight(.semibold))
                                .foregroundStyle(idx < currentStage ? EaseTokens.green : (idx == currentStage ? EaseTokens.coralDeep : EaseTokens.inkTertiary))

                            Text(label.replacingOccurrences(of: "…", with: ""))
                                .font(.subheadline.weight(idx <= currentStage ? .semibold : .regular))
                                .foregroundStyle(idx <= currentStage ? EaseTokens.ink : EaseTokens.inkTertiary)

                            Spacer()
                        }
                    }
                }
                .padding(16)
                .easeCard()
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .navigationTitle("Processing")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .task {
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.6)) {
                currentStage = 1
                progress = 0.38
            }

            try? await Task.sleep(for: .milliseconds(1300))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.6)) {
                currentStage = 2
                progress = 0.68
            }

            try? await Task.sleep(for: .milliseconds(1300))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.6)) {
                progress = 0.90
            }

            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.4)) {
                currentStage = 3
                progress = 1.0
            }

            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            openMinutes()
        }
    }

    private func openMinutes() {
        if let idx = store.path.lastIndex(of: .analyzing(meetingId: meetingId)) {
            store.path[idx] = .minutes(meetingId: meetingId)
        } else {
            store.push(.minutes(meetingId: meetingId))
        }
    }
}
