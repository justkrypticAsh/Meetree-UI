import SwiftUI

struct UpNextCardView: View {
    let meeting: ScheduledMeeting
    let threadName: String
    let onStart: () -> Void

    var body: some View {
        Button(action: onStart) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    HStack(spacing: 5) {
                        Image(systemName: "clock.fill")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(EaseTokens.coral)
                        Text(meeting.time)
                            .font(.caption.weight(.bold).monospacedDigit())
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.10))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .strokeBorder(EaseTokens.coral.opacity(0.38), lineWidth: 0.75)
                    )

                    Text(meeting.threadId != nil ? "Linked Meeting" : "Standalone")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.84))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.10))
                        .clipShape(Capsule())

                    Spacer()
                }
                .padding(.bottom, 14)

                Text(meeting.title)
                    .font(.title3.weight(.bold))
                    .tracking(-0.4)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)

                if meeting.threadId != nil {
                    Text("Linked to \(threadName)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.white.opacity(0.72))
                        .padding(.top, 4)
                }

                Spacer(minLength: 16)

                HStack {
                    HStack(spacing: 8) {
                        AvatarStack(participants: meeting.participants, borderColor: Color(hex: 0x1B1A20))
                        Text("+\(meeting.participants.count) Members")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Color.white.opacity(0.80))
                    }

                    Spacer()

                    Text("Start")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(EaseTokens.ink)
                        .padding(.horizontal, 18)
                        .frame(height: 36)
                        .background(Color.white)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 16)
            .background {
                ZStack(alignment: .topTrailing) {
                    LinearGradient(
                        colors: [Color(hex: 0x571434), Color(hex: 0x420E26), Color(hex: 0x2F091B)],
                        startPoint: .topTrailing,
                        endPoint: .bottomLeading
                    )

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.black.opacity(0.30), Color.black.opacity(0.10), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 56
                            )
                        )
                        .frame(width: 112, height: 112)
                        .offset(x: 26, y: -26)

                    Circle()
                        .stroke(Color.white.opacity(0.12), lineWidth: 18)
                        .frame(width: 112, height: 112)
                        .offset(x: 34, y: -34)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: EaseTokens.radiusUpNext, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: EaseTokens.radiusUpNext, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.22), Color.white.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
            .shadow(color: Color.black.opacity(0.18), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Up next: \(meeting.title) at \(meeting.time). Tap to start recording.")
    }
}

#Preview {
    UpNextCardView(
        meeting: ScheduledMeeting(
            id: "s1",
            title: "Frontend Staging Walkthrough",
            dateKey: MeetreeStore.todayKey,
            time: "3:30 PM",
            threadId: "t1",
            participants: ["Priya Nair", "Rohan Verma"]
        ),
        threadName: "Website Revamp",
        onStart: {}
    )
    .padding()
    .background(EaseTokens.bg)
}
