import SwiftUI

struct AvatarStack: View {
    let participants: [String]
    var borderColor: Color = Color(hex: 0x232127)

    var body: some View {
        HStack(spacing: -7) {
            ForEach(Array(participants.prefix(3).enumerated()), id: \.offset) { idx, name in
                Text(initials(for: name))
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 26, height: 26)
                    .background(idx == 1 ? EaseTokens.lilacDeep : EaseTokens.coral)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(borderColor, lineWidth: 2)
                    )
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(participants.count) participants")
    }

    private func initials(for name: String) -> String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }
}

#Preview {
    AvatarStack(participants: ["Aarav Sharma", "Priya Nair", "Rohan Verma"])
        .padding()
        .background(Color(hex: 0x232127))
}
