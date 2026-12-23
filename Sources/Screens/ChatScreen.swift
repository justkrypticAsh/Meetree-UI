import SwiftUI
import UIKit

struct ChatScreen: View {
    @Environment(MeetreeStore.self) private var store
    @State private var input = ""
    @State private var showSettings = false
    @State private var showHistory = false
    @State private var copiedMessageId: UUID?

    @AppStorage("meetree_bot_concise") private var conciseReplies = true
    @AppStorage("meetree_bot_context") private var includeMeetingContext = true

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        if store.chat.count <= 1 {
                            BotWelcomeHero { prompt in
                                withAnimation(EaseTokens.springAnimation) {
                                    store.sendBotQuery(prompt)
                                }
                            }
                            .padding(.top, 12)
                        }

                        ForEach(store.chat) { msg in
                            if msg.isUser {
                                HStack {
                                    Spacer(minLength: 52)
                                    Text(msg.text)
                                        .font(.subheadline.weight(.medium))
                                        .lineSpacing(3.5)
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(EaseTokens.ink)
                                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                }
                                .id(msg.id)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                            } else {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack(spacing: 8) {
                                        MeetreeFaceAvatar(pose: .curious, size: 26)
                                        Text("Meetree")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(EaseTokens.ink)
                                    }

                                    Text(msg.text)
                                        .font(.subheadline)
                                        .lineSpacing(4)
                                        .foregroundStyle(EaseTokens.ink)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .padding(14)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .easeCard(cornerRadius: 18)

                                    HStack(spacing: 14) {
                                        Button {
                                            UIPasteboard.general.string = msg.text
                                            copiedMessageId = msg.id
                                            store.showToast("Copied response")
                                            Task {
                                                try? await Task.sleep(for: .seconds(1.6))
                                                if copiedMessageId == msg.id {
                                                    copiedMessageId = nil
                                                }
                                            }
                                        } label: {
                                            Label(
                                                copiedMessageId == msg.id ? "Copied" : "Copy",
                                                systemImage: copiedMessageId == msg.id ? "checkmark" : "doc.on.doc"
                                            )
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(copiedMessageId == msg.id ? EaseTokens.green : EaseTokens.inkSecondary)
                                        }
                                        .buttonStyle(.plain)

                                        Spacer()
                                    }
                                    .padding(.horizontal, 4)
                                }
                                .id(msg.id)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
                .onChange(of: store.chat.count) { _, _ in
                    if let last = store.chat.last {
                        withAnimation(EaseTokens.springAnimation) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 6) {
                VStack(spacing: 10) {
                    TextField("Message Meetree…", text: $input, axis: .vertical)
                        .font(.subheadline)
                        .foregroundStyle(EaseTokens.ink)
                        .lineLimit(1...4)
                        .submitLabel(.send)
                        .onSubmit(send)

                    HStack(spacing: 12) {
                        Menu {
                            Button {
                                sendQuick("Summarize uploaded audio recording")
                            } label: {
                                Label("Summarize Audio", systemImage: "waveform")
                            }
                            Button {
                                sendQuick("Summarize attached MoM PDF")
                            } label: {
                                Label("Summarize MoM PDF", systemImage: "doc.richtext")
                            }
                            Button {
                                sendQuick("Summarize attached meeting transcript")
                            } label: {
                                Label("Attach Transcript", systemImage: "doc.text")
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(EaseTokens.inkSecondary)
                        }
                        .accessibilityLabel("Attach audio or MoM PDF to summarize")

                        Button {
                            store.showToast("Voice input ready")
                        } label: {
                            Image(systemName: "mic")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(EaseTokens.inkSecondary)
                                .frame(width: 30, height: 30)
                                .background(EaseTokens.surfaceMuted)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Voice input")

                        Spacer()

                        Button(action: send) {
                            Image(systemName: "arrow.up")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(
                                    input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? EaseTokens.inkSecondary.opacity(0.35)
                                        : EaseTokens.coral
                                )
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel("Send message")
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(EaseTokens.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(EaseTokens.border, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 4)

                Text("Meetree AI can make mistakes. Verify important meeting notes.")
                    .font(.caption2)
                    .foregroundStyle(EaseTokens.inkSecondary.opacity(0.8))
            }
            .padding(.horizontal, 14)
            .padding(.top, 4)
            .padding(.bottom, 8)
        }
        .navigationTitle("Meetree Bot")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    withAnimation(EaseTokens.springAnimation) {
                        store.startNewChat()
                    }
                    store.showToast("Started new chat")
                } label: {
                    Image(systemName: "square.and.pencil")
                        .font(.body.weight(.semibold))
                }
                .foregroundStyle(EaseTokens.ink)
                .accessibilityLabel("New Chat")

                Menu {
                    Button {
                        showHistory = true
                    } label: {
                        Label("Chat History", systemImage: "clock.arrow.circlepath")
                    }

                    Button {
                        showSettings = true
                    } label: {
                        Label("Bot Settings", systemImage: "slider.horizontal.3")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.body.weight(.semibold))
                }
                .foregroundStyle(EaseTokens.ink)
                .accessibilityLabel("Chat Options")
            }
        }
        .sheet(isPresented: $showHistory) {
            ChatHistorySheet()
                .environment(store)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
        .sheet(isPresented: $showSettings) {
            BotSettingsSheet(
                conciseReplies: $conciseReplies,
                includeMeetingContext: $includeMeetingContext,
                onClearChat: {
                    store.clearChat()
                    store.showToast("Chat history cleared")
                }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(28)
        }
    }

    private func send() {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        input = ""
        withAnimation(EaseTokens.springAnimation) {
            store.sendBotQuery(q)
        }
    }

    private func sendQuick(_ prompt: String) {
        withAnimation(EaseTokens.springAnimation) {
            store.sendBotQuery(prompt)
        }
    }
}

private struct BotWelcomeHero: View {
    let onSelectPrompt: (String) -> Void

    private let prompts: [(icon: String, title: String, subtitle: String, query: String)] = [
        ("sparkles", "Summarize latest meeting", "Key takeaways & decisions", "Summarize my latest meeting"),
        ("checklist", "Pending action items", "Check what's due soon", "Show open action items"),
        ("paperplane", "Share latest MoM", "Send recap to participants", "Send latest MoM"),
        ("magnifyingglass", "Search decisions", "Find past agreements", "What was decided in Website Revamp?")
    ]

    var body: some View {
        VStack(spacing: 16) {
            MeetreeMascotView(pose: .curious, size: 68, style: .float)

            VStack(spacing: 4) {
                Text("How can I help today?")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(EaseTokens.ink)
                Text("Ask about meetings, action items, or MoM recaps")
                    .font(.caption)
                    .foregroundStyle(EaseTokens.inkSecondary)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(prompts, id: \.title) { item in
                    Button {
                        onSelectPrompt(item.query)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            Image(systemName: item.icon)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(EaseTokens.coralDeep)
                                .frame(width: 26, height: 26)
                                .background(EaseTokens.coralSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                            Text(item.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(EaseTokens.ink)
                                .lineLimit(1)

                            Text(item.subtitle)
                                .font(.caption2)
                                .foregroundStyle(EaseTokens.inkSecondary)
                                .lineLimit(1)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .easeCard(cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.bottom, 6)
    }
}

private struct ChatHistorySheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        if store.chatHistory.isEmpty {
                            VStack(spacing: 10) {
                                MeetreeMascotView(pose: .empty, size: 56, style: .float)
                                Text("No past conversations")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.ink)
                                Text("Your previous chats with Meetree Bot will appear here.")
                                    .font(.caption)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(24)
                            .frame(maxWidth: .infinity)
                            .easeCard(cornerRadius: 20)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(store.chatHistory.enumerated()), id: \.element.id) { idx, session in
                                    HStack(spacing: 12) {
                                        Button {
                                            withAnimation(EaseTokens.springAnimation) {
                                                store.loadChatSession(session)
                                            }
                                            dismiss()
                                        } label: {
                                            HStack(spacing: 12) {
                                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                                    .font(.caption.weight(.bold))
                                                    .foregroundStyle(EaseTokens.coralDeep)
                                                    .frame(width: 32, height: 32)
                                                    .background(EaseTokens.coralSoft)
                                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                                                VStack(alignment: .leading, spacing: 3) {
                                                    Text(session.title)
                                                        .font(.subheadline.weight(.semibold))
                                                        .foregroundStyle(EaseTokens.ink)
                                                        .lineLimit(1)

                                                    if let lastReply = session.messages.last {
                                                        Text(lastReply.text)
                                                            .font(.caption)
                                                            .foregroundStyle(EaseTokens.inkSecondary)
                                                            .lineLimit(1)
                                                    }
                                                }

                                                Spacer(minLength: 6)

                                                Text(session.timestamp)
                                                    .font(.caption2.weight(.medium))
                                                    .foregroundStyle(EaseTokens.inkSecondary)
                                            }
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)

                                        Button {
                                            withAnimation(EaseTokens.springAnimation) {
                                                store.deleteChatSession(id: session.id)
                                            }
                                        } label: {
                                            Image(systemName: "trash")
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(EaseTokens.inkSecondary.opacity(0.7))
                                                .frame(width: 28, height: 28)
                                                .background(EaseTokens.surfaceMuted)
                                                .clipShape(Circle())
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("Delete conversation")
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 13)

                                    if idx < store.chatHistory.count - 1 {
                                        Divider()
                                            .overlay(EaseTokens.border)
                                            .padding(.leading, 60)
                                    }
                                }
                            }
                            .easeCard(cornerRadius: 20)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Chat History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .cancel) {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }
}

private struct BotSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var conciseReplies: Bool
    @Binding var includeMeetingContext: Bool
    let onClearChat: () -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        // Grouped white card matching New Meeting sheet theme
                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                Image(systemName: "text.alignleft")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(EaseTokens.coralDeep)
                                    .frame(width: 30, height: 30)
                                    .background(EaseTokens.coralSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Concise Responses")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(EaseTokens.ink)
                                    Text("Keep answers short and scannable")
                                        .font(.caption2)
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }

                                Spacer()

                                Toggle("", isOn: $conciseReplies)
                                    .labelsHidden()
                                    .tint(EaseTokens.coral)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)

                            Divider()
                                .overlay(EaseTokens.border)
                                .padding(.leading, 58)

                            HStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(EaseTokens.lilacDeep)
                                    .frame(width: 30, height: 30)
                                    .background(EaseTokens.lilacSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Use Meeting Context")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(EaseTokens.ink)
                                    Text("Reference recent MoMs & decisions")
                                        .font(.caption2)
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }

                                Spacer()

                                Toggle("", isOn: $includeMeetingContext)
                                    .labelsHidden()
                                    .tint(EaseTokens.coral)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                        }
                        .easeCard(cornerRadius: 20)

                        Button {
                            onClearChat()
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "trash.fill")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Color(hex: 0xD93829))
                                    .frame(width: 30, height: 30)
                                    .background(Color(hex: 0xD93829, alpha: 0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                                Text("Delete Chat History")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color(hex: 0xD93829))

                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .easeCard(cornerRadius: 20)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Bot Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .cancel) {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ChatScreen()
            .environment(MeetreeStore())
    }
}
