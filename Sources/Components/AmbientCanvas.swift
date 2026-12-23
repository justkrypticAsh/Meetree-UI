import SwiftUI

struct AmbientCanvas: View {
    var body: some View {
        ZStack {
            EaseTokens.canvasWashGradient

            RadialGradient(
                colors: [Color(hex: 0xFF6B35, alpha: 0.11), .clear],
                center: UnitPoint(x: 0.12, y: 0.04),
                startRadius: 0,
                endRadius: 240
            )

            RadialGradient(
                colors: [Color(hex: 0xD8B0F8, alpha: 0.22), .clear],
                center: UnitPoint(x: 0.92, y: 0.10),
                startRadius: 0,
                endRadius: 250
            )
        }
        .ignoresSafeArea()
    }
}

struct EaseChip: View {
    enum Style {
        case muted
        case coral
        case green
        case amber
        case custom(bg: Color, fg: Color)
    }

    let text: String
    var style: Style = .muted

    private var colors: (bg: Color, fg: Color) {
        switch style {
        case .muted:
            return (EaseTokens.surfaceMuted, EaseTokens.inkSecondary)
        case .coral:
            return (EaseTokens.coralSoft, EaseTokens.coralDeep)
        case .green:
            return (EaseTokens.greenSoft, EaseTokens.green)
        case .amber:
            return (EaseTokens.amberSoft, EaseTokens.amber)
        case let .custom(bg, fg):
            return (bg, fg)
        }
    }

    var body: some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(colors.fg)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(colors.bg)
            .clipShape(Capsule())
    }
}

struct SectionHeaderRow: View {
    let title: String
    var trailingText: String?
    var trailingColor: Color = EaseTokens.inkSecondary
    var actionTitle: String?
    var showsChevron: Bool = false
    var action: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            if let action, actionTitle == nil, showsChevron {
                Button(action: action) {
                    HStack(spacing: 4) {
                        Text(title)
                        Image(systemName: "chevron.right")
                            .font(.caption2.weight(.bold))
                    }
                    .font(.footnote.weight(.bold))
                    .tracking(0.5)
                    .foregroundStyle(EaseTokens.inkSecondary)
                }
                .buttonStyle(.plain)

                Spacer()
            } else {
                Text(title)
                    .font(.footnote.weight(.bold))
                    .tracking(0.5)
                    .foregroundStyle(EaseTokens.inkSecondary)

                Spacer()

                if let action {
                    Button(action: action) {
                        HStack(spacing: 4) {
                            if let actionTitle {
                                Text(actionTitle)
                            }
                            if showsChevron || actionTitle == nil {
                                Image(systemName: "chevron.right")
                                    .font(.caption2.weight(.bold))
                            }
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(EaseTokens.coralDeep)
                    }
                    .buttonStyle(.plain)
                } else if let trailingText {
                    Text(trailingText)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(trailingColor)
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 10)
    }
}

#Preview {
    ZStack {
        AmbientCanvas()
        VStack(alignment: .leading) {
            SectionHeaderRow(title: "Up next", trailingText: "2 today", trailingColor: EaseTokens.coral)
            EaseChip(text: "Important", style: .coral)
        }
        .padding()
    }
}
