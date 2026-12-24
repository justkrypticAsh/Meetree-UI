import SwiftUI

struct ThreadDeckCardView: View {
    let thread: MeetingThread
    let meetingCount: Int
    var openTaskCount: Int = 0
    var totalTaskCount: Int = 0
    var latestMeetingTitle: String? = nil
    var index: Int = 0
    var expansionProgress: CGFloat = 0
    let onTap: () -> Void

    private var tasksLabel: String {
        if totalTaskCount == 0 {
            return "0 tasks"
        }
        if openTaskCount == 0 {
            return "\(totalTaskCount) done"
        }
        return "\(openTaskCount) open"
    }

    private var tasksIconName: String {
        if totalTaskCount == 0 {
            return "checklist"
        }
        return openTaskCount == 0 ? "checkmark.circle.fill" : "checklist"
    }

    private var isCoralCard: Bool {
        index.isMultiple(of: 2)
    }

    // Reference-matched Coral-Orange & Soft Lilac with subtle, non-dark gradients
    private var backgroundGradient: LinearGradient {
        if isCoralCard {
            return LinearGradient(
                colors: [Color(hex: 0xCE4E24), Color(hex: 0xDD6237), Color(hex: 0xEA7B52)],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            return LinearGradient(
                colors: [Color(hex: 0xF3E2FF), Color(hex: 0xE6C6FA)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var primaryTextColor: Color {
        isCoralCard ? .white : EaseTokens.ink
    }

    private var secondaryTextColor: Color {
        isCoralCard ? Color.white.opacity(0.95) : EaseTokens.ink.opacity(0.74)
    }

    private var pillBackground: Color {
        isCoralCard ? Color.white.opacity(0.24) : Color.white.opacity(0.68)
    }

    private var pillTextColor: Color {
        isCoralCard ? .white : Color(hex: 0x522882)
    }

    private var clampedProgress: CGFloat {
        min(1, max(0, expansionProgress))
    }

    private var detailOpacity: Double {
        Double(min(1, max(0, (clampedProgress - 0.22) / 0.78)))
    }

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .stroke(
                        isCoralCard ? Color.white.opacity(0.14) : Color(hex: 0x7A3EB8, alpha: 0.10),
                        lineWidth: 16
                    )
                    .frame(width: 108, height: 108)
                    .offset(x: 34, y: -34)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(isCoralCard ? 0.14 : 0.42), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 56
                        )
                    )
                    .frame(width: 112, height: 112)
                    .offset(x: 24, y: -24)

                VStack(alignment: .leading, spacing: 0) {
                    // Top metadata row: date on left, meeting count pill on right
                    HStack(alignment: .center, spacing: 6) {
                        HStack(spacing: 5) {
                            Image(systemName: "waveform")
                                .font(.caption2.weight(.bold))
                            Text(thread.lastDate)
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(secondaryTextColor)

                        Spacer(minLength: 8)

                        HStack(spacing: 6) {
                            Label(tasksLabel, systemImage: tasksIconName)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(isCoralCard ? .white : Color(hex: 0x522882))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(isCoralCard ? Color.black.opacity(0.20) : Color(hex: 0x7A3EB8, alpha: 0.14))
                                .clipShape(Capsule())

                            Text("\(meetingCount) \(meetingCount == 1 ? "Meeting" : "Meetings")")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(pillTextColor)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(pillBackground)
                                .clipShape(Capsule())
                        }
                    }

                    // Single persistent title view for continuous Magic Move morphing (no blip)
                    Text(thread.name)
                        .font(.title3.weight(.bold))
                        .tracking(-0.35)
                        .foregroundStyle(primaryTextColor)
                        .lineLimit(1)
                        .scaleEffect(1.0 + (0.12 * (1.0 - clampedProgress)), anchor: .leading)
                        .padding(.top, 16 - (6 * clampedProgress))

                    // Overview details smoothly revealed as card expands
                    VStack(alignment: .leading, spacing: 0) {
                        Text(thread.brief)
                            .font(.subheadline)
                            .lineSpacing(3)
                            .foregroundStyle(secondaryTextColor)
                            .multilineTextAlignment(.leading)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 6)

                        if let latestMeetingTitle, !latestMeetingTitle.isEmpty {
                            HStack(spacing: 6) {
                                Image(systemName: "text.bubble.fill")
                                    .font(.caption2.weight(.semibold))
                                Text("Latest: \(latestMeetingTitle)")
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(primaryTextColor.opacity(0.92))
                            .padding(.top, 10)
                        }

                        if totalTaskCount > 0 {
                            let doneCount = totalTaskCount - openTaskCount
                            HStack(spacing: 6) {
                                Image(systemName: "checklist")
                                    .font(.caption2.weight(.semibold))
                                Text("Action items: \(doneCount) done · \(openTaskCount) open")
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                            }
                            .foregroundStyle(primaryTextColor.opacity(0.88))
                            .padding(.top, 5)
                        }
                    }
                    .opacity(detailOpacity)
                    .frame(maxHeight: clampedProgress > 0.02 ? nil : 0, alignment: .top)
                    .clipped()
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 12)
            }
            .frame(maxWidth: .infinity, minHeight: 96 + (56 * clampedProgress), alignment: .topLeading)
            .background(backgroundGradient)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(isCoralCard ? 0.28 : 0.75), lineWidth: 0.9)
            )
            .shadow(color: Color.black.opacity(0.14), radius: 12, x: 0, y: 6)
            .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: -1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(thread.name), \(meetingCount) meetings")
    }
}

#Preview {
    VStack(spacing: -18) {
        ThreadDeckCardView(
            thread: MeetingThread(
                id: "t1",
                tone: .coral,
                name: "Website Revamp",
                brief: "Checkout flow & typography sign-off.",
                lastDate: "Yesterday"
            ),
            meetingCount: 2,
            openTaskCount: 2,
            totalTaskCount: 4,
            index: 0,
            expansionProgress: 0,
            onTap: {}
        )
        ThreadDeckCardView(
            thread: MeetingThread(
                id: "t2",
                tone: .lilac,
                name: "Series A Diligence",
                brief: "Net retention audit & ESOP pool review.",
                lastDate: "2d ago"
            ),
            meetingCount: 3,
            openTaskCount: 1,
            totalTaskCount: 2,
            index: 1,
            expansionProgress: 0,
            onTap: {}
        )
    }
    .padding()
}
