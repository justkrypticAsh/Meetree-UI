import SwiftUI

struct ThreadDetailScreen: View {
    @Environment(MeetreeStore.self) private var store
    let threadId: String

    @State private var isManagingMeetings = false
    @State private var pendingDeleteMeeting: Meeting? = nil
    @State private var showDeleteGroupConfirm = false

    private var thread: MeetingThread? {
        store.thread(for: threadId)
    }

    private var threadMeetings: [Meeting] {
        store.meetings.filter { $0.threadId == threadId }
    }

    private var uniqueParticipants: [String] {
        var seen = Set<String>()
        var result: [String] = []
        for m in threadMeetings {
            for p in m.participants where !seen.contains(p) {
                seen.insert(p)
                result.append(p)
            }
            for item in m.actionItems where !item.owner.isEmpty && !seen.contains(item.owner) {
                seen.insert(item.owner)
                result.append(item.owner)
            }
        }
        return result
    }

    private struct ParticipantTaskSummary: Identifiable {
        var id: String { name }
        let name: String
        let done: Int
        let pending: Int
        var total: Int { done + pending }
    }

    private var participantTaskSummaries: [ParticipantTaskSummary] {
        let allItems = threadMeetings.flatMap(\.actionItems)
        return uniqueParticipants.map { person in
            let personItems = allItems.filter { $0.owner == person }
            let doneCount = personItems.filter(\.done).count
            let pendingCount = personItems.count - doneCount
            return ParticipantTaskSummary(name: person, done: doneCount, pending: pendingCount)
        }
    }

    private var isCoralThread: Bool {
        let idx = store.threads.firstIndex(where: { $0.id == threadId }) ?? 0
        return idx.isMultiple(of: 2)
    }

    private var relatedChanges: [ChangeItem] {
        store.changes.filter { c in
            threadMeetings.contains { $0.id == c.meetingId }
        }
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            if let thread {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Airy Editorial Header: Title first, then label + date, then brief
                        VStack(alignment: .leading, spacing: 8) {
                            Text(thread.name)
                                .font(.largeTitle.weight(.bold))
                                .tracking(-0.8)
                                .foregroundStyle(EaseTokens.ink)

                            HStack(spacing: 8) {
                                Text("Linked Meeting")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(isCoralThread ? EaseTokens.coralDeep : EaseTokens.lilacDeep)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(isCoralThread ? EaseTokens.coralSoft : EaseTokens.lilacSoft)
                                    .clipShape(Capsule())

                                Text("·")
                                    .foregroundStyle(EaseTokens.inkSecondary)

                                Text("Updated \(thread.lastDate)")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                            }

                            Text(thread.brief)
                                .font(.subheadline)
                                .lineSpacing(3.5)
                                .foregroundStyle(EaseTokens.inkSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 2)
                        }
                        .padding(.bottom, 22)

                        // Full-width "What changed" Hero Card -> opens Overall Minutes for the entire group
                        let latestChange = relatedChanges.first
                        ThreadChangeBentoCard(
                            text: latestChange?.text ?? "All meetings synced",
                            time: latestChange?.time ?? thread.lastDate,
                            meetingCount: threadMeetings.count,
                            participants: uniqueParticipants
                        ) {
                            store.push(.threadInsights(threadId: thread.id))
                        }
                        .padding(.bottom, 28)

                        // Additional Changes (only if more than 1 change exists)
                        if relatedChanges.count > 1 {
                            SectionHeaderRow(title: "Earlier updates")

                            VStack(spacing: 0) {
                                ForEach(Array(relatedChanges.dropFirst().enumerated()), id: \.element.id) { idx, change in
                                    Button {
                                        store.push(.minutes(meetingId: change.meetingId))
                                    } label: {
                                        HStack(spacing: 12) {
                                            Image(systemName: "sparkle")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(EaseTokens.lilacDeep)
                                                .frame(width: 28, height: 28)
                                                .background(EaseTokens.lilacSoft)
                                                .clipShape(Circle())

                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(change.text)
                                                    .font(.subheadline.weight(.semibold))
                                                    .foregroundStyle(EaseTokens.ink)
                                                Text(change.time)
                                                    .font(.caption2)
                                                    .foregroundStyle(EaseTokens.inkSecondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(EaseTokens.inkSecondary.opacity(0.5))
                                        }
                                        .padding(14)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)

                                    if idx < relatedChanges.count - 2 {
                                        Divider().padding(.leading, 54)
                                    }
                                }
                            }
                            .easeCard(cornerRadius: 20)
                            .padding(.bottom, 24)
                        }

                        // Participants & Task Completion (before Timeline)
                        if !participantTaskSummaries.isEmpty {
                            SectionHeaderRow(
                                title: "Participants",
                                trailingText: "\(participantTaskSummaries.count)",
                                trailingColor: EaseTokens.inkSecondary
                            )

                            VStack(spacing: 0) {
                                ForEach(Array(participantTaskSummaries.enumerated()), id: \.element.id) { idx, stat in
                                    ParticipantTaskRow(
                                        name: stat.name,
                                        done: stat.done,
                                        pending: stat.pending,
                                        avatarColor: avatarTint(for: stat.name)
                                    )

                                    if idx < participantTaskSummaries.count - 1 {
                                        Divider().padding(.leading, 62)
                                    }
                                }
                            }
                            .easeCard(cornerRadius: 20)
                            .padding(.bottom, 24)
                        }

                        // Chronological Timeline
                        SectionHeaderRow(
                            title: "Timeline",
                            trailingText: isManagingMeetings ? nil : "\(threadMeetings.count)",
                            trailingColor: EaseTokens.inkSecondary,
                            actionTitle: isManagingMeetings ? "Done" : nil,
                            action: isManagingMeetings ? {
                                withAnimation(EaseTokens.springAnimation) {
                                    isManagingMeetings = false
                                }
                            } : nil
                        )

                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(threadMeetings.enumerated()), id: \.element.id) { idx, m in
                                HStack(alignment: .top, spacing: 12) {
                                    VStack(spacing: 0) {
                                        Circle()
                                            .fill(idx == 0 ? EaseTokens.coral : EaseTokens.lilacDeep)
                                            .frame(width: 10, height: 10)
                                            .overlay(Circle().stroke(.white, lineWidth: 2))
                                            .padding(.top, 18)

                                        if idx < threadMeetings.count - 1 {
                                            Rectangle()
                                                .fill(EaseTokens.border)
                                                .frame(width: 2)
                                                .frame(maxHeight: .infinity)
                                                .padding(.top, 4)
                                        }
                                    }
                                    .frame(width: 12)

                                    HStack(alignment: .center, spacing: 10) {
                                        MeetingCardView(meeting: m) {
                                            store.push(.minutes(meetingId: m.id))
                                        }

                                        if isManagingMeetings {
                                            Button {
                                                pendingDeleteMeeting = m
                                            } label: {
                                                Image(systemName: "minus.circle.fill")
                                                    .font(.title3)
                                                    .foregroundStyle(Color(hex: 0xD93829))
                                            }
                                            .buttonStyle(.plain)
                                            .transition(.scale.combined(with: .opacity))
                                            .accessibilityLabel("Delete \(m.title)")
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
                .navigationTitle(thread.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    isManagingMeetings.toggle()
                                }
                            } label: {
                                Label(
                                    isManagingMeetings ? "Done Managing" : "Delete a Meeting",
                                    systemImage: isManagingMeetings ? "checkmark" : "minus.circle"
                                )
                            }

                            Divider()

                            Button(role: .destructive) {
                                showDeleteGroupConfirm = true
                            } label: {
                                Label("Delete Group", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.body.weight(.semibold))
                        }
                        .foregroundStyle(EaseTokens.ink)
                        .accessibilityLabel("Meeting Group Options")
                    }
                }
                .confirmationDialog(
                    "Delete “\(pendingDeleteMeeting?.title ?? "Meeting")”?",
                    isPresented: Binding(
                        get: { pendingDeleteMeeting != nil },
                        set: { if !$0 { pendingDeleteMeeting = nil } }
                    ),
                    titleVisibility: .visible
                ) {
                    Button("Delete Meeting", role: .destructive) {
                        if let m = pendingDeleteMeeting {
                            withAnimation(EaseTokens.springAnimation) {
                                store.deleteMeeting(id: m.id)
                            }
                        }
                        pendingDeleteMeeting = nil
                    }
                    Button("Cancel", role: .cancel) {
                        pendingDeleteMeeting = nil
                    }
                } message: {
                    Text("This removes the meeting and its minutes from \(thread.name).")
                }
                .confirmationDialog(
                    "Delete “\(thread.name)”?",
                    isPresented: $showDeleteGroupConfirm,
                    titleVisibility: .visible
                ) {
                    Button("Delete Group", role: .destructive) {
                        store.deleteThread(id: thread.id)
                        store.pop()
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("This will delete this linked meeting group and its meetings.")
                }
            }
        }
    }
}

private struct ParticipantTaskRow: View {
    let name: String
    let done: Int
    let pending: Int
    let avatarColor: Color

    private var total: Int { done + pending }

    private var initials: String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }

    private var displayDots: (filled: Int, empty: Int) {
        guard total > 0 else { return (0, 0) }
        let maxDots = 6
        if total <= maxDots {
            return (done, pending)
        }
        let filled = Int((Double(done) / Double(total) * Double(maxDots)).rounded())
        return (filled, max(0, maxDots - filled))
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(initials)
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(avatarColor)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(EaseTokens.ink)
                    .lineLimit(1)

                Text(total == 0 ? "No tasks assigned" : "\(done) done · \(pending) pending")
                    .font(.caption)
                    .foregroundStyle(EaseTokens.inkSecondary)
            }

            Spacer(minLength: 8)

            if total > 0 {
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        ForEach(0..<displayDots.filled, id: \.self) { _ in
                            Circle()
                                .fill(EaseTokens.green)
                                .frame(width: 8, height: 8)
                        }
                        ForEach(0..<displayDots.empty, id: \.self) { _ in
                            Circle()
                                .strokeBorder(EaseTokens.coralDeep, lineWidth: 1.5)
                                .frame(width: 8, height: 8)
                        }
                    }

                    Text("\(done)/\(total)")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(pending == 0 ? EaseTokens.green : EaseTokens.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(pending == 0 ? EaseTokens.greenSoft : EaseTokens.surfaceMuted)
                        .clipShape(Capsule())
                }
            } else {
                Text("0/0")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(EaseTokens.inkTertiary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

private func avatarTint(for name: String) -> Color {
    let lower = name.lowercased()
    if lower.contains("priya") { return EaseTokens.lilacDeep }
    if lower.contains("rohan") { return EaseTokens.coralDeep }
    if lower.contains("kabir") { return Color(hex: 0x2F6B5E) }
    if lower.contains("neha") { return Color(hex: 0xB45309) }
    return EaseTokens.ink
}

private struct CompactPillLabelStyle: LabelStyle {
    let background: Color

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
            configuration.title
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(background)
        .clipShape(Capsule())
    }
}

private struct ThreadStatPill: View {
    let icon: String
    let value: String
    let label: String
    let tint: Color
    let softTint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2.weight(.bold))
                .foregroundStyle(tint)
            Text(value)
                .font(.caption.weight(.bold).monospacedDigit())
                .foregroundStyle(EaseTokens.ink)
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(EaseTokens.inkSecondary)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(EaseTokens.surface)
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(EaseTokens.border, lineWidth: 0.8)
        )
    }
}

private struct ThreadChangeBentoCard: View {
    let text: String
    let time: String
    let meetingCount: Int
    let participants: [String]
    let onTap: () -> Void

    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(hex: 0xDF5C32),
                Color(hex: 0xBD5388),
                Color(hex: 0x8F4BE8)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .stroke(Color.white.opacity(0.15), lineWidth: 18)
                    .frame(width: 120, height: 120)
                    .offset(x: 34, y: -34)

                VStack(alignment: .leading, spacing: 12) {
                    Label("What changed", systemImage: "sparkles")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black.opacity(0.18))
                        .clipShape(Capsule())

                    Text(text)
                        .font(.title3.weight(.bold))
                        .lineSpacing(3)
                        .foregroundStyle(.white)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(time)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(backgroundGradient)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(
                color: Color(hex: 0x8F4BE8, alpha: 0.20),
                radius: 16,
                x: 0,
                y: 8
            )
        }
        .buttonStyle(.plain)
    }
}

struct ThreadInsightsScreen: View {
    @Environment(MeetreeStore.self) private var store
    let threadId: String

    private var thread: MeetingThread? {
        store.thread(for: threadId)
    }

    private var threadMeetings: [Meeting] {
        store.meetings.filter { $0.threadId == threadId }
    }

    private var allDecisions: [(text: String, meeting: Meeting)] {
        threadMeetings.flatMap { m in m.decisions.map { ($0, m) } }
    }

    private var allClaims: [(text: String, meeting: Meeting)] {
        threadMeetings.flatMap { m in
            let list = m.claims.isEmpty ? [m.summary] : m.claims
            return list.map { ($0, m) }
        }
    }

    private var allQuestions: [(text: String, meeting: Meeting)] {
        threadMeetings.flatMap { m in m.openQuestions.map { ($0, m) } }
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            if let thread {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(thread.name)
                                .font(.title2.weight(.heavy))
                                .foregroundStyle(EaseTokens.ink)
                            Text("Combined minutes across \(threadMeetings.count) linked meetings")
                                .font(.caption)
                                .foregroundStyle(EaseTokens.inkSecondary)
                        }
                        .padding(.bottom, 16)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Overall Summary")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(EaseTokens.lilacDeep)
                            Text(thread.brief)
                                .font(.subheadline)
                                .foregroundStyle(EaseTokens.ink)
                                .lineSpacing(3)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .easeCard(cornerRadius: 18)
                        .padding(.bottom, 20)

                        if !allDecisions.isEmpty {
                            SectionHeaderRow(
                                title: "Decisions",
                                trailingText: "\(allDecisions.count)",
                                trailingColor: EaseTokens.green
                            )
                            InsightGroupCard(
                                items: allDecisions,
                                icon: "checkmark",
                                iconColor: EaseTokens.green,
                                iconBg: EaseTokens.greenSoft
                            ) { meetingId in
                                store.push(.minutes(meetingId: meetingId))
                            }
                            .padding(.bottom, 20)
                        }

                        if !allClaims.isEmpty {
                            SectionHeaderRow(
                                title: "Claims & Key Points",
                                trailingText: "\(allClaims.count)",
                                trailingColor: EaseTokens.lilacDeep
                            )
                            InsightGroupCard(
                                items: allClaims,
                                icon: "text.quote",
                                iconColor: EaseTokens.lilacDeep,
                                iconBg: EaseTokens.lilacSoft
                            ) { meetingId in
                                store.push(.minutes(meetingId: meetingId))
                            }
                            .padding(.bottom, 20)
                        }

                        if !allQuestions.isEmpty {
                            SectionHeaderRow(
                                title: "Open Questions",
                                trailingText: "\(allQuestions.count)",
                                trailingColor: EaseTokens.coralDeep
                            )
                            InsightGroupCard(
                                items: allQuestions,
                                icon: "questionmark",
                                iconColor: EaseTokens.coralDeep,
                                iconBg: EaseTokens.coralSoft
                            ) { meetingId in
                                store.push(.minutes(meetingId: meetingId))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
                .navigationTitle("Overall Minutes")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

private struct InsightGroupCard: View {
    let items: [(text: String, meeting: Meeting)]
    let icon: String
    let iconColor: Color
    let iconBg: Color
    let onTapMeeting: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { idx, entry in
                Button {
                    onTapMeeting(entry.meeting.id)
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: icon)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(iconColor)
                            .frame(width: 24, height: 24)
                            .background(iconBg)
                            .clipShape(Circle())
                            .padding(.top, 2)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(entry.text)
                                .font(.subheadline.weight(.medium))
                                .lineSpacing(3)
                                .foregroundStyle(EaseTokens.ink)
                                .multilineTextAlignment(.leading)

                            Text("\(entry.meeting.title) · \(entry.meeting.date)")
                                .font(.caption2)
                                .foregroundStyle(EaseTokens.inkSecondary)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(EaseTokens.inkSecondary.opacity(0.5))
                            .padding(.top, 4)
                    }
                    .padding(15)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if idx < items.count - 1 {
                    Divider().padding(.leading, 51)
                }
            }
        }
        .easeCard(cornerRadius: 20)
    }
}

#Preview {
    NavigationStack {
        ThreadDetailScreen(threadId: "t1")
            .environment(MeetreeStore())
    }
}
