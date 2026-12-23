import SwiftUI

struct WatchScreen: View {
    @Environment(MeetreeStore.self) private var store
    @State private var pulse = false

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Apple Watch Hardware Mockup with Crown & Side Button
                    ZStack(alignment: .trailing) {
                        // Digital Crown + Side Button
                        VStack(spacing: 14) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color(hex: 0x2B2B30))
                                .frame(width: 8, height: 28)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color(hex: 0x2B2B30))
                                .frame(width: 5, height: 34)
                        }
                        .offset(x: 6, y: -6)

                        VStack(spacing: 8) {
                            ZStack {
                                if store.watchPaired {
                                    Circle()
                                        .stroke(EaseTokens.coral.opacity(0.35), lineWidth: 2)
                                        .frame(width: 24, height: 24)
                                        .scaleEffect(pulse ? 1.4 : 0.9)
                                        .opacity(pulse ? 0.0 : 1.0)
                                }
                                Circle()
                                    .fill(store.watchPaired ? Color(hex: 0xFF5733) : EaseTokens.inkSecondary)
                                    .frame(width: 10, height: 10)
                            }
                            .padding(.bottom, 4)

                            Text("Meetree")
                                .font(.title3.weight(.heavy))
                                .foregroundStyle(.white)

                            Text(store.watchPaired ? "Paired & Ready" : "Disconnected")
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.70))
                        }
                        .frame(width: 158, height: 192)
                        .background(Color(hex: 0x141416))
                        .clipShape(RoundedRectangle(cornerRadius: 42, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 42, style: .continuous)
                                .stroke(Color(hex: 0x2B2B30), lineWidth: 4.5)
                        )
                        .shadow(color: Color.black.opacity(0.22), radius: 22, x: 0, y: 14)
                    }
                    .padding(.top, 36)
                    .padding(.bottom, 24)

                    Text("One-Tap Capture")
                        .font(.title.weight(.heavy))
                        .tracking(-0.7)
                        .foregroundStyle(EaseTokens.ink)
                        .padding(.bottom, 6)

                    Text("Start, pause, and bookmark key moments directly from your wrist.")
                        .font(.subheadline)
                        .foregroundStyle(EaseTokens.inkSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 22)

                    // Graphical Wrist Capabilities
                    VStack(spacing: 0) {
                        WatchFeatureRow(
                            icon: "record.circle",
                            iconBg: EaseTokens.coralSoft,
                            iconColor: EaseTokens.coralDeep,
                            title: "Instant Wrist Record",
                            subtitle: "Launches background capture from complication"
                        )
                        Divider().padding(.leading, 60)
                        WatchFeatureRow(
                            icon: "bookmark.fill",
                            iconBg: EaseTokens.lilacSoft,
                            iconColor: EaseTokens.lilacDeep,
                            title: "Crown Double-Tap Bookmark",
                            subtitle: "Tags key quotes with haptic confirmation"
                        )
                        Divider().padding(.leading, 60)
                        WatchFeatureRow(
                            icon: "arrow.triangle.2.circlepath",
                            iconBg: EaseTokens.greenSoft,
                            iconColor: EaseTokens.green,
                            title: "Offline Auto-Sync",
                            subtitle: "Transfers audio cleanly when iPhone is nearby"
                        )
                    }
                    .easeCard()
                    .padding(.bottom, 22)

                    Button {
                        withAnimation(EaseTokens.springAnimation) {
                            store.watchPaired.toggle()
                        }
                        store.hapticTrigger += 1
                        store.showToast(store.watchPaired ? "Watch paired" : "Watch unpaired")
                    } label: {
                        Text(store.watchPaired ? "Disconnect Watch" : "Pair Apple Watch")
                            .font(.body.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(EaseTokens.ink)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                pulse = true
            }
        }
        .navigationTitle("Apple Watch")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct WatchFeatureRow: View {
    let icon: String
    let iconBg: Color
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(iconColor)
                .frame(width: 34, height: 34)
                .background(iconBg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(EaseTokens.ink)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(EaseTokens.inkSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

#Preview {
    NavigationStack {
        WatchScreen()
            .environment(MeetreeStore())
    }
}
