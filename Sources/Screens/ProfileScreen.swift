import SwiftUI

struct ProfileScreen: View {
    @Environment(MeetreeStore.self) private var store
    @State private var showEditProfile = false

    var body: some View {
        @Bindable var bindableStore = store

        GeometryReader { geo in
            let heroHeight = geo.size.height * 0.50

            ZStack(alignment: .top) {
                EaseTokens.bg.ignoresSafeArea()

                // Fixed 50% Human Portrait Hero behind the draggable sheet
                Image("ProfileAvatar")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: heroHeight, alignment: .center)
                    .clipped()
                    .ignoresSafeArea(edges: .top)

                // Controllable / Draggable Sheet gliding smoothly over the portrait
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Color.clear
                            .frame(height: max(heroHeight - 36, 260))

                        VStack(alignment: .leading, spacing: 0) {
                            // Drag Handle Indicator
                            HStack {
                                Spacer()
                                Capsule()
                                    .fill(Color.black.opacity(0.16))
                                    .frame(width: 40, height: 5)
                                Spacer()
                            }
                            .padding(.top, 10)
                            .padding(.bottom, 14)
                            // Refined Left-Aligned User Info + Subscription Badge
                            HStack(alignment: .top, spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(store.profile.name)
                                        .font(.title.weight(.heavy))
                                        .tracking(-0.7)
                                        .foregroundStyle(EaseTokens.ink)

                                    Text(store.profile.role)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkSecondary)

                                    Label(store.profile.email, systemImage: "envelope.fill")
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(EaseTokens.inkSecondary.opacity(0.9))
                                        .padding(.top, 2)
                                }

                                Spacer(minLength: 8)

                                HStack(spacing: 5) {
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 10, weight: .bold))
                                    Text(store.profile.plan)
                                        .font(.caption.weight(.bold))
                                }
                                .foregroundStyle(EaseTokens.coralDeep)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(EaseTokens.coralSoft)
                                .clipShape(Capsule())
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .easeCard(cornerRadius: 22)
                            .padding(.bottom, 22)

                            // Apple Ecosystem Section (Watch -> Shortcuts -> Siri -> Calendar & Reminders)
                            SectionHeaderRow(title: "Apple Ecosystem")

                            VStack(spacing: 0) {
                                // 1. Apple Watch
                                Button {
                                    store.push(.watch)
                                } label: {
                                    HStack(spacing: 12) {
                                        AppleWatchLogoBadge()

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Apple Watch")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(EaseTokens.ink)
                                            Text(store.watchPaired ? "Paired · Wrist capture ready" : "Not paired")
                                                .font(.caption)
                                                .foregroundStyle(store.watchPaired ? EaseTokens.green : EaseTokens.inkSecondary)
                                        }

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(EaseTokens.inkTertiary)
                                    }
                                    .padding(.horizontal, 15)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                Divider().padding(.leading, 62)

                                // 2. Shortcuts (opens dedicated ShortcutsScreen, right below Apple Watch)
                                Button {
                                    store.push(.shortcuts)
                                } label: {
                                    HStack(spacing: 12) {
                                        AppleShortcutsLogoBadge()

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Shortcuts")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(EaseTokens.ink)
                                            Text("Action Button & Control Center")
                                                .font(.caption)
                                                .foregroundStyle(EaseTokens.inkSecondary)
                                        }

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(EaseTokens.inkTertiary)
                                    }
                                    .padding(.horizontal, 15)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                Divider().padding(.leading, 62)

                                // 3. Siri
                                HStack(spacing: 12) {
                                    SiriOrbLogoBadge()

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Siri")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                        Text("“Hey Siri, start Meetree recording”")
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }

                                    Spacer()

                                    Toggle("Siri", isOn: $bindableStore.siriEnabled)
                                        .labelsHidden()
                                        .tint(EaseTokens.green)
                                }
                                .padding(.horizontal, 15)
                                .padding(.vertical, 12)

                                Divider().padding(.leading, 62)

                                // 4. Calendar & Reminders
                                HStack(spacing: 12) {
                                    AppleCalendarLogoBadge()

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Calendar & Reminders")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                        Text("Sync meetings & due action items")
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }

                                    Spacer()

                                    Toggle("Calendar & Reminders", isOn: $bindableStore.calendarRemindersSync)
                                        .labelsHidden()
                                        .tint(EaseTokens.green)
                                }
                                .padding(.horizontal, 15)
                                .padding(.vertical, 12)
                            }
                            .easeCard(cornerRadius: 20)
                            .padding(.bottom, 20)

                            // Settings Navigation Card
                            Button {
                                store.push(.settings)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "gearshape.fill")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 34, height: 34)
                                        .background(Color(hex: 0x636366))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("Settings")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                        Text("Privacy, transcription & account")
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkTertiary)
                                }
                                .padding(.horizontal, 15)
                                .padding(.vertical, 13)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .easeCard(cornerRadius: 20)
                        }
                        .padding(.horizontal, 14)
                        .padding(.bottom, 44)
                        .background(EaseTokens.bg)
                        .clipShape(
                            UnevenRoundedRectangle(
                                topLeadingRadius: 28,
                                bottomLeadingRadius: 0,
                                bottomTrailingRadius: 0,
                                topTrailingRadius: 28,
                                style: .continuous
                            )
                        )
                        .shadow(color: Color.black.opacity(0.10), radius: 18, x: 0, y: -6)
                    }
                }
                .ignoresSafeArea(edges: .top)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showEditProfile = true
                } label: {
                    Label("Edit", systemImage: "pencil")
                        .labelStyle(.titleAndIcon)
                        .font(.subheadline.weight(.semibold))
                }
                .accessibilityLabel("Edit Profile")
            }
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileSheet()
                .environment(store)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
    }
}

struct ShortcutsScreen: View {
    @Environment(MeetreeStore.self) private var store

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Header Banner
                    HStack(spacing: 14) {
                        AppleShortcutsLogoBadge()
                            .scaleEffect(1.25)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("Apple Shortcuts")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(EaseTokens.ink)
                            Text("Start recording in one tap from your iPhone hardware or Control Center.")
                                .font(.caption)
                                .foregroundStyle(EaseTokens.inkSecondary)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .easeCard(cornerRadius: 20)

                    // Action Button Card
                    ShortcutDetailCard(
                        icon: "button.vertical.left.press.fill",
                        badgeColor: EaseTokens.coralSoft,
                        iconColor: EaseTokens.coralDeep,
                        title: "Action Button",
                        subtitle: "Side Button Hardware Trigger",
                        description: "Press and hold the iPhone Action Button to immediately launch Meetree and start capturing audio.",
                        isAdded: store.actionButtonShortcutAdded
                    ) {
                        withAnimation(EaseTokens.springAnimation) {
                            store.actionButtonShortcutAdded.toggle()
                        }
                        store.showToast(
                            store.actionButtonShortcutAdded
                                ? "Action Button shortcut added"
                                : "Action Button shortcut removed"
                        )
                    }

                    // Control Center Card
                    ShortcutDetailCard(
                        icon: "switch.2",
                        badgeColor: EaseTokens.lilacSoft,
                        iconColor: EaseTokens.lilacDeep,
                        title: "iPhone Control Center",
                        subtitle: "Quick Control Toggle",
                        description: "Swipe down from the top-right corner of your iPhone to start or pause a meeting anytime.",
                        isAdded: store.controlCenterShortcutAdded
                    ) {
                        withAnimation(EaseTokens.springAnimation) {
                            store.controlCenterShortcutAdded.toggle()
                        }
                        store.showToast(
                            store.controlCenterShortcutAdded
                                ? "Control Center shortcut added"
                                : "Control Center shortcut removed"
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Shortcuts")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ShortcutDetailCard: View {
    let icon: String
    let badgeColor: Color
    let iconColor: Color
    let title: String
    let subtitle: String
    let description: String
    let isAdded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(iconColor)
                    .frame(width: 44, height: 44)
                    .background(badgeColor)
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(EaseTokens.ink)
                    Text(subtitle)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(EaseTokens.inkSecondary)
                }

                Spacer()

                Button(action: onTap) {
                    Label(isAdded ? "Added" : "Add", systemImage: isAdded ? "checkmark" : "plus")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(isAdded ? EaseTokens.green : .white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(isAdded ? EaseTokens.greenSoft : EaseTokens.ink)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            Text(description)
                .font(.subheadline)
                .lineSpacing(3.5)
                .foregroundStyle(EaseTokens.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .easeCard(cornerRadius: 22)
    }
}

struct SettingsScreen: View {
    @Environment(MeetreeStore.self) private var store
    @Namespace private var privacyNS
    @State private var showSignOutConfirm = false
    @State private var activeIntegration: IntegrationKind? = nil

    var body: some View {
        @Bindable var bindableStore = store

        List {
            // Privacy & AI Processing (Cloud-based vs On-device with clear explanation)
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 4) {
                        ForEach(PrivacyMode.allCases) { mode in
                            let active = store.profile.privacy == mode
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    store.profile.privacy = mode
                                    store.hapticTrigger += 1
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: mode == .cloud ? "icloud.fill" : "iphone")
                                        .font(.caption.weight(.semibold))
                                    Text(mode.rawValue)
                                        .font(.footnote.weight(.semibold))
                                }
                                .foregroundStyle(active ? EaseTokens.ink : EaseTokens.inkSecondary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background {
                                    if active {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(EaseTokens.surface)
                                            .shadow(color: Color.black.opacity(0.08), radius: 4, y: 1)
                                            .matchedGeometryEffect(id: "settingsPrivacy", in: privacyNS)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(4)
                    .background(EaseTokens.surfaceMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                    VStack(alignment: .leading, spacing: 6) {
                        Label(
                            store.profile.privacy == .cloud ? "How Cloud-based works" : "How On-device works",
                            systemImage: "info.circle.fill"
                        )
                        .font(.caption.weight(.bold))
                        .foregroundStyle(EaseTokens.coralDeep)

                        Text(
                            store.profile.privacy == .cloud
                                ? "Audio and transcripts are processed on encrypted cloud servers for the fastest multi-speaker summaries and action item extraction."
                                : "All audio, transcription, and summaries run 100% locally on your iPhone’s Apple Neural Engine—nothing ever leaves your device."
                        )
                        .font(.caption)
                        .lineSpacing(3)
                        .foregroundStyle(EaseTokens.inkSecondary)
                    }
                    .padding(.top, 2)
                }
                .padding(.vertical, 6)
            } header: {
                Text("Privacy & AI Processing")
            }

            // Capture & Transcription (no duplicate Watch/Calendar toggles)
            Section("Capture & Transcription") {
                SettingsToggleRow(
                    icon: "waveform",
                    iconColor: .orange,
                    title: "Auto-Transcribe",
                    isOn: $bindableStore.autoTranscribe
                )
                SettingsToggleRow(
                    icon: "sparkles",
                    iconColor: .purple,
                    title: "Smart Highlights",
                    isOn: $bindableStore.smartHighlights
                )
                SettingsToggleRow(
                    icon: "bookmark.fill",
                    iconColor: .indigo,
                    title: "Haptic Bookmarks",
                    isOn: $bindableStore.hapticBookmarks
                )
            }

            // Notifications & Integrations
            Section("Notifications & Integrations") {
                SettingsToggleRow(
                    icon: "bell.badge.fill",
                    iconColor: .red,
                    title: "Meeting & Due Reminders",
                    isOn: $bindableStore.notificationsEnabled
                )

                Button {
                    activeIntegration = .asana
                } label: {
                    HStack(spacing: 12) {
                        AsanaLogoBadge()
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Asana")
                                .foregroundStyle(EaseTokens.ink)
                            if store.asanaConnected && !store.asanaWorkspace.isEmpty {
                                Text(store.asanaWorkspace)
                                    .font(.caption)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                            }
                        }
                        Spacer()
                        Text(store.asanaConnected ? "Connected" : "Add")
                            .font(.subheadline)
                            .foregroundStyle(store.asanaConnected ? EaseTokens.green : EaseTokens.inkSecondary)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(EaseTokens.inkTertiary)
                    }
                }

                Button {
                    activeIntegration = .jira
                } label: {
                    HStack(spacing: 12) {
                        JiraLogoBadge()
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Jira")
                                .foregroundStyle(EaseTokens.ink)
                            if store.jiraConnected && !store.jiraDomain.isEmpty {
                                Text(store.jiraDomain)
                                    .font(.caption)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                            }
                        }
                        Spacer()
                        Text(store.jiraConnected ? "Connected" : "Add")
                            .font(.subheadline)
                            .foregroundStyle(store.jiraConnected ? EaseTokens.green : EaseTokens.inkSecondary)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(EaseTokens.inkTertiary)
                    }
                }
            }

            // App & Guide
            Section("App") {
                Button {
                    withAnimation(EaseTokens.springAnimation) {
                        store.path = []
                        store.showOnboarding = true
                    }
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(icon: "play.circle.fill", color: .orange)
                        Text("Replay App Intro")
                            .foregroundStyle(EaseTokens.ink)
                    }
                }

                HStack(spacing: 12) {
                    SettingsIconBadge(icon: "info.circle.fill", color: .gray)
                    Text("Version")
                    Spacer()
                    Text("1.0 (Meetree Pro)")
                        .foregroundStyle(EaseTokens.inkSecondary)
                }
            }

            // Sign Out
            Section {
                Button(role: .destructive) {
                    showSignOutConfirm = true
                } label: {
                    HStack {
                        Spacer()
                        Text("Sign Out")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(EaseTokens.bg.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .confirmationDialog("Sign out of Meetree?", isPresented: $showSignOutConfirm, titleVisibility: .visible) {
            Button("Sign Out", role: .destructive) {
                withAnimation(EaseTokens.springAnimation) {
                    store.path = []
                    store.showOnboarding = true
                }
                store.showToast("Signed out")
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You can sign back in anytime to access your meetings and MoMs.")
        }
        .sheet(item: $activeIntegration) { kind in
            IntegrationSetupSheet(kind: kind)
                .environment(store)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
    }
}

private enum IntegrationKind: String, Identifiable {
    case asana = "Asana"
    case jira = "Jira"

    var id: String { rawValue }
}

private struct IntegrationSetupSheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let kind: IntegrationKind

    @State private var primaryField = ""
    @State private var secondaryField = ""
    @State private var tokenField = ""

    private var isConnected: Bool {
        kind == .asana ? store.asanaConnected : store.jiraConnected
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        HStack(spacing: 14) {
                            if kind == .asana {
                                AsanaLogoBadge()
                                    .scaleEffect(1.3)
                            } else {
                                JiraLogoBadge()
                                    .scaleEffect(1.3)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Connect \(kind.rawValue)")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(EaseTokens.ink)
                                Text(
                                    kind == .asana
                                        ? "Push meeting action items directly into Asana tasks."
                                        : "Create Jira issues directly from meeting action items."
                                )
                                .font(.caption)
                                .foregroundStyle(EaseTokens.inkSecondary)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .easeCard(cornerRadius: 20)

                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                Text(kind == .asana ? "Workspace" : "Site URL")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .frame(width: 88, alignment: .leading)
                                TextField(
                                    kind == .asana ? "e.g. Meetree Product" : "e.g. meetree.atlassian.net",
                                    text: $primaryField
                                )
                                .font(.subheadline)
                                .textInputAutocapitalization(.never)
                                .foregroundStyle(EaseTokens.ink)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)

                            Divider().padding(.leading, 16)

                            HStack(spacing: 12) {
                                Text(kind == .asana ? "Project" : "Project Key")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .frame(width: 88, alignment: .leading)
                                TextField(
                                    kind == .asana ? "e.g. Website Revamp" : "e.g. MTR",
                                    text: $secondaryField
                                )
                                .font(.subheadline)
                                .foregroundStyle(EaseTokens.ink)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)

                            Divider().padding(.leading, 16)

                            HStack(spacing: 12) {
                                Text("API Token")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .frame(width: 88, alignment: .leading)
                                SecureField("Paste access token", text: $tokenField)
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.ink)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                        }
                        .easeCard(cornerRadius: 20)

                        Button {
                            if kind == .asana {
                                store.asanaWorkspace = primaryField.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                    ? "Meetree Product"
                                    : primaryField.trimmingCharacters(in: .whitespacesAndNewlines)
                                store.asanaProject = secondaryField.trimmingCharacters(in: .whitespacesAndNewlines)
                                store.asanaConnected = true
                            } else {
                                store.jiraDomain = primaryField.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                    ? "meetree.atlassian.net"
                                    : primaryField.trimmingCharacters(in: .whitespacesAndNewlines)
                                store.jiraProjectKey = secondaryField.trimmingCharacters(in: .whitespacesAndNewlines)
                                store.jiraConnected = true
                            }
                            store.showToast("\(kind.rawValue) connected")
                            dismiss()
                        } label: {
                            Text(isConnected ? "Update \(kind.rawValue) Connection" : "Connect \(kind.rawValue)")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(EaseTokens.coral)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)

                        if isConnected {
                            Button(role: .destructive) {
                                if kind == .asana {
                                    store.asanaConnected = false
                                    store.asanaWorkspace = ""
                                    store.asanaProject = ""
                                } else {
                                    store.jiraConnected = false
                                    store.jiraDomain = ""
                                    store.jiraProjectKey = ""
                                }
                                store.showToast("\(kind.rawValue) disconnected")
                                dismiss()
                            } label: {
                                Text("Disconnect \(kind.rawValue)")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color(hex: 0xD93829))
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle(kind.rawValue)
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
            .onAppear {
                if kind == .asana {
                    primaryField = store.asanaWorkspace
                    secondaryField = store.asanaProject
                } else {
                    primaryField = store.jiraDomain
                    secondaryField = store.jiraProjectKey
                }
            }
        }
    }
}

struct AsanaLogoMark: View {
    var size: CGFloat = 16
    var color: Color = Color(hex: 0xF06A6A)

    var body: some View {
        let dot = size * 0.36
        ZStack {
            Circle()
                .fill(color)
                .frame(width: dot, height: dot)
                .offset(y: -size * 0.25)

            Circle()
                .fill(color)
                .frame(width: dot, height: dot)
                .offset(x: -size * 0.26, y: size * 0.20)

            Circle()
                .fill(color)
                .frame(width: dot, height: dot)
                .offset(x: size * 0.26, y: size * 0.20)
        }
        .frame(width: size, height: size)
    }
}

struct AsanaLogoBadge: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color(hex: 0xFFF0F0))
                .frame(width: 28, height: 28)
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(Color(hex: 0xF06A6A, alpha: 0.28), lineWidth: 0.7)
                )
            AsanaLogoMark(size: 16, color: Color(hex: 0xF06A6A))
        }
    }
}

struct JiraLogoMark: View {
    var size: CGFloat = 16

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.14, style: .continuous)
                .fill(Color(hex: 0x0052CC))
                .frame(width: size * 0.44, height: size * 0.44)
                .rotationEffect(.degrees(45))
                .offset(x: -size * 0.16, y: size * 0.16)

            RoundedRectangle(cornerRadius: size * 0.14, style: .continuous)
                .fill(Color(hex: 0x2684FF))
                .frame(width: size * 0.44, height: size * 0.44)
                .rotationEffect(.degrees(45))
                .offset(x: size * 0.16, y: -size * 0.16)
        }
        .frame(width: size, height: size)
    }
}

struct JiraLogoBadge: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color(hex: 0xEEF5FF))
                .frame(width: 28, height: 28)
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(Color(hex: 0x2684FF, alpha: 0.28), lineWidth: 0.7)
                )
            JiraLogoMark(size: 16)
        }
    }
}

private struct EditProfileSheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var role = ""
    @State private var email = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        Image("ProfileAvatar")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 84, height: 84)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 3))
                            .shadow(color: Color.black.opacity(0.10), radius: 8, y: 4)

                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                Text("Name")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .frame(width: 56, alignment: .leading)
                                TextField("Full name", text: $name)
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.ink)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)

                            Divider().padding(.leading, 16)

                            HStack(spacing: 12) {
                                Text("Role")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .frame(width: 56, alignment: .leading)
                                TextField("Role", text: $role)
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.ink)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)

                            Divider().padding(.leading, 16)

                            HStack(spacing: 12) {
                                Text("Email")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .frame(width: 56, alignment: .leading)
                                TextField("Email", text: $email)
                                    .font(.subheadline)
                                    .keyboardType(.emailAddress)
                                    .textInputAutocapitalization(.never)
                                    .foregroundStyle(EaseTokens.ink)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                        }
                        .easeCard(cornerRadius: 20)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(EaseTokens.inkSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !cleanName.isEmpty {
                            store.profile.name = cleanName
                            let parts = cleanName.split(separator: " ")
                            let initials = "\(parts.first?.prefix(1) ?? "")\(parts.dropFirst().first?.prefix(1) ?? "")".uppercased()
                            if !initials.isEmpty {
                                store.profile.initials = initials
                            }
                        }
                        let cleanRole = role.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !cleanRole.isEmpty { store.profile.role = cleanRole }
                        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !cleanEmail.isEmpty { store.profile.email = cleanEmail }
                        store.showToast("Profile updated")
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(EaseTokens.coralDeep)
                }
            }
            .onAppear {
                name = store.profile.name
                role = store.profile.role
                email = store.profile.email
            }
        }
    }
}

private struct AppleWatchLogoBadge: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(hex: 0x1C1C1E))
                .frame(width: 34, height: 34)
            Image(systemName: "applewatch")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
        }
    }
}

private struct SiriOrbLogoBadge: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x1B1438), Color(hex: 0x0E0B1E)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 34, height: 34)

            Circle()
                .fill(
                    AngularGradient(
                        colors: [
                            Color(hex: 0xFF4F9A),
                            Color(hex: 0x8F4BE8),
                            Color(hex: 0x26C6FF),
                            Color(hex: 0x3EE5B1),
                            Color(hex: 0xFF4F9A)
                        ],
                        center: .center
                    )
                )
                .frame(width: 22, height: 22)
                .blur(radius: 1.2)

            Circle()
                .stroke(Color.white.opacity(0.65), lineWidth: 1.2)
                .frame(width: 15, height: 15)
        }
    }
}

struct AppleCalendarLogoBadge: View {
    var size: CGFloat = 34
    var dueLabel: String? = nil

    private var targetDate: Date {
        let cal = Calendar.current
        switch dueLabel {
        case "Due tomorrow":
            return cal.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        case "Due this week":
            return cal.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        case "Overdue":
            return cal.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        default:
            return Date()
        }
    }

    private var dayNumber: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "d"
        return fmt.string(from: targetDate)
    }

    var body: some View {
        let cornerRadius = size * (10.0 / 34.0)
        let headerHeight = size * (10.0 / 34.0)
        let fontSize = size * (14.0 / 34.0)

        VStack(spacing: 0) {
            Color(hex: 0xFF3B30)
                .frame(height: headerHeight)
            ZStack {
                Color.white
                Text(dayNumber)
                    .font(.system(size: fontSize, weight: .bold).monospacedDigit())
                    .foregroundStyle(Color(hex: 0x1C1C1E))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Color.black.opacity(0.12), lineWidth: 0.7)
        )
    }
}

private struct AppleShortcutsLogoBadge: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(hex: 0x1E1D2B))
                .frame(width: 34, height: 34)

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x3B9EFF), Color(hex: 0x2CD4B0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 14, height: 14)
                .rotationEffect(.degrees(45))
                .offset(y: 4)

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFF5A6E), Color(hex: 0xFF3B8D)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 14, height: 14)
                .rotationEffect(.degrees(45))
                .offset(y: -4)
        }
    }
}

private struct ShortcutAddSubRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let isAdded: Bool
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(EaseTokens.coralDeep)
                .frame(width: 28, height: 28)
                .background(EaseTokens.coralSoft)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(EaseTokens.ink)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(EaseTokens.inkSecondary)
            }

            Spacer()

            Button(action: onTap) {
                Label(isAdded ? "Added" : "Add", systemImage: isAdded ? "checkmark" : "plus")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(isAdded ? EaseTokens.green : .white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(isAdded ? EaseTokens.greenSoft : EaseTokens.ink)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(EaseTokens.surfaceMuted.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

private struct SettingsToggleRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            HStack(spacing: 12) {
                SettingsIconBadge(icon: icon, color: iconColor)
                Text(title)
                    .foregroundStyle(EaseTokens.ink)
            }
        }
        .tint(EaseTokens.green)
    }
}

private struct SettingsIconBadge: View {
    let icon: String
    let color: Color

    var body: some View {
        Image(systemName: icon)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 28, height: 28)
            .background(color)
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
    }
}

private struct ProfileToggleRow: View {
    let icon: String
    let iconBg: Color
    let iconColor: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 34, height: 34)
                .background(iconBg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(EaseTokens.ink)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(EaseTokens.inkSecondary)
            }

            Spacer()

            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .tint(EaseTokens.green)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 11)
    }
}

#Preview {
    NavigationStack {
        ProfileScreen()
            .environment(MeetreeStore())
    }
}
