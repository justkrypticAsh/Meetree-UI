import SwiftUI

struct UpNextCardView: View {
    let meeting: ScheduledMeeting
    let threadName: String
    let onStart: () -> Void

    @State private var isExpanded = false

    private var trimmedVenue: String {
        meeting.venue.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var agendaPoints: [String] {
        meeting.agendaPoints
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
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

                HStack(alignment: .center) {
                    HStack(spacing: 8) {
                        AvatarStack(participants: meeting.participants, borderColor: Color(hex: 0x1B1A20))
                        Text("+\(meeting.participants.count) Members")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Color.white.opacity(0.80))
                    }

                    Spacer()

                    Button(action: onStart) {
                        Text("Start")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(EaseTokens.ink)
                            .padding(.horizontal, 18)
                            .frame(height: 36)
                            .background(Color.white)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                if !trimmedVenue.isEmpty {
                    HStack(spacing: 7) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(EaseTokens.coral)

                        Text(trimmedVenue)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.white.opacity(0.92))
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.10))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.7)
                    )
                    .padding(.top, 10)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onStart)

            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    Rectangle()
                        .fill(Color.white.opacity(0.12))
                        .frame(height: 0.75)
                        .padding(.top, 12)

                    Text("Agenda")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(0.8)
                        .textCase(.uppercase)
                        .foregroundStyle(Color.white.opacity(0.56))
                        .padding(.top, 2)

                    if agendaPoints.isEmpty {
                        Text("No agenda points added yet.")
                            .font(.footnote)
                            .foregroundStyle(Color.white.opacity(0.65))
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(Array(agendaPoints.enumerated()), id: \.offset) { _, point in
                                HStack(alignment: .top, spacing: 8) {
                                    Circle()
                                        .fill(EaseTokens.coral)
                                        .frame(width: 5, height: 5)
                                        .padding(.top, 6)

                                    Text(point)
                                        .font(.footnote.weight(.medium))
                                        .foregroundStyle(Color.white.opacity(0.90))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Bottom-center chevron toggle to expand/collapse agenda points
            Button {
                withAnimation(EaseTokens.springAnimation) {
                    isExpanded.toggle()
                }
            } label: {
                Image(systemName: "chevron.down")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.white.opacity(0.72))
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .frame(maxWidth: .infinity)
                    .frame(height: 24)
                    .padding(.top, 8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isExpanded ? "Hide agenda" : "Show agenda")
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 8)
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
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    UpNextCardView(
        meeting: ScheduledMeeting(
            id: "s1",
            title: "Frontend Staging Walkthrough",
            agenda: "Verify UPI retry UX on mobile Safari\nSign off checkout token freeze",
            venue: "Studio Room 3B · HQ",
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
