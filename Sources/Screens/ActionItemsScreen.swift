import SwiftUI

struct ActionItemsScreen: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.openURL) private var openURL
    let meetingId: String?

    @State private var segment: AssignmentSegment = .assignedToMe
    @State private var dueFilter: DueFilter = .all
    @State private var showPushSheet = false
    @State private var remindersAdded = false
    @State private var pushedAsana = false
    @State private var pushedJira = false
    @Namespace private var bubbleNS

    private enum AssignmentSegment: String, CaseIterable, Identifiable {
        case assignedToMe = "Assigned to me"
        case assignedByMe = "Assigned by me"

        var id: String { rawValue }
    }

    private enum DueFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case overdue = "Overdue"
        case dueSoon = "Due Soon"

        var id: String { rawValue }
    }

    private var targetMeeting: Meeting? {
        guard let meetingId else { return nil }
        return store.meeting(for: meetingId)
    }

    private var allEntries: [MeetreeStore.ActionItemEntry] {
        if let m = targetMeeting {
            return m.actionItems.map {
                MeetreeStore.ActionItemEntry(item: $0, meetingId: m.id, meetingTitle: m.title)
            }
        }
        return store.meetings.flatMap { m in
            m.actionItems.map {
                MeetreeStore.ActionItemEntry(item: $0, meetingId: m.id, meetingTitle: m.title)
            }
        }
    }

    private var openEntries: [MeetreeStore.ActionItemEntry] {
        allEntries.filter { !$0.item.done }
    }

    private var totalItemsCount: Int {
        allEntries.count
    }

    private var doneItemsCount: Int {
        allEntries.filter { $0.item.done }.count
    }

    private var completionRatio: Double {
        guard totalItemsCount > 0 else { return 0 }
        return Double(doneItemsCount) / Double(totalItemsCount)
    }

    private var segmentEntries: [MeetreeStore.ActionItemEntry] {
        if segment == .assignedToMe {
            return openEntries.filter { $0.item.owner == store.profile.name }
        }
        return openEntries.filter { $0.item.owner != store.profile.name }
    }

    private var filteredEntries: [MeetreeStore.ActionItemEntry] {
        switch dueFilter {
        case .all:
            return segmentEntries
        case .overdue:
            return segmentEntries.filter { isOverdue($0.item) }
        case .dueSoon:
            return segmentEntries.filter { isDueSoon($0.item) }
        }
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Top 30-40% Area: Clean Progress Ring (Asana/Jira moved to bottom Push Tasks sheet)
                    ActionItemsGaugeCard(
                        doneCount: doneItemsCount,
                        totalCount: totalItemsCount,
                        progress: completionRatio
                    )
                    .padding(.bottom, 16)

                    // Segment Control directly below Gauge
                    Picker("Assignment", selection: $segment.animation(EaseTokens.springAnimation)) {
                        ForEach(AssignmentSegment.allCases) { seg in
                            Text(seg.rawValue).tag(seg)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.bottom, 12)

                    // 3 Bubble Filters (All, Overdue, Due Soon)
                    HStack(spacing: 8) {
                        ForEach(DueFilter.allCases) { filter in
                            let active = dueFilter == filter
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    dueFilter = filter
                                }
                            } label: {
                                Text(filter.rawValue)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(active ? .white : EaseTokens.inkSecondary)
                                    .padding(.horizontal, 14)
                                    .frame(height: 34)
                                    .background {
                                        ZStack {
                                            Capsule()
                                                .fill(EaseTokens.surface)
                                                .overlay(Capsule().stroke(EaseTokens.border, lineWidth: 1))

                                            if active {
                                                Capsule()
                                                    .fill(bubbleActiveColor(for: filter))
                                                    .matchedGeometryEffect(id: "dueBubble", in: bubbleNS)
                                            }
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 14)

                    // Open Action Items (no date on card, no chevron)
                    VStack(spacing: 10) {
                        if filteredEntries.isEmpty {
                            HStack(spacing: 12) {
                                MeetreeMascotView(pose: .happy, size: 44, style: .float)
                                Text(emptyMessage)
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                Spacer()
                            }
                            .padding(14)
                            .easeCard()
                        } else {
                            ForEach(filteredEntries) { entry in
                                actionItemCard(entry)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 12) {
                    Button {
                        showPushSheet = true
                    } label: {
                        Label("Push Tasks", systemImage: "paperplane.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(EaseTokens.ink)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        withAnimation(EaseTokens.springAnimation) {
                            remindersAdded = true
                        }
                        store.showToast("Opening Apple Reminders…")
                        if let url = URL(string: "x-apple-reminderkit://") {
                            openURL(url)
                        }
                    } label: {
                        Label(
                            remindersAdded ? "Added" : "Add Reminders",
                            systemImage: remindersAdded ? "checkmark.circle.fill" : "bell.badge.fill"
                        )
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(remindersAdded ? EaseTokens.green : EaseTokens.ink)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 12)
                .background(
                    LinearGradient(
                        colors: [EaseTokens.bg.opacity(0.0), EaseTokens.bg.opacity(0.95), EaseTokens.bg],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
            .sheet(isPresented: $showPushSheet) {
                PushTasksShareSheet(
                    entries: openEntries,
                    pushedAsana: $pushedAsana,
                    pushedJira: $pushedJira
                )
                .environment(store)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
            }
            .onScrollGeometryChange(for: CGFloat.self) { geo in
                geo.contentOffset.y + geo.contentInsets.top
            } action: { _, offset in
                if offset > 36 && !store.isAskBarCollapsed {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                        store.isAskBarCollapsed = true
                    }
                } else if offset < 12 && store.isAskBarCollapsed {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                        store.isAskBarCollapsed = false
                    }
                }
            }
        }
        .navigationTitle(targetMeeting?.title ?? "Action Items")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var emptyMessage: String {
        switch dueFilter {
        case .all:
            return segment == .assignedToMe ? "No tasks assigned to you." : "No delegated tasks pending."
        case .overdue:
            return "No overdue tasks."
        case .dueSoon:
            return "No tasks due soon."
        }
    }

    private func actionItemCard(_ entry: MeetreeStore.ActionItemEntry) -> some View {
        let isAssignedToMe = segment == .assignedToMe
        let overdue = isOverdue(entry.item)
        let dueSoon = isDueSoon(entry.item)

        return Button {
            store.push(.minutes(meetingId: entry.meetingId))
        } label: {
            VStack(alignment: .leading, spacing: 9) {
                // Top Row: Project / Meeting Title + Overdue / Due Soon badge
                HStack(alignment: .center, spacing: 8) {
                    Text(entry.meetingTitle)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(EaseTokens.inkSecondary)
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    if overdue {
                        Text("Overdue")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color(hex: 0xB82824))
                            .clipShape(Capsule())
                    } else if dueSoon {
                        Text("Due Soon")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color(hex: 0xC84316))
                            .clipShape(Capsule())
                    }
                }

                // Main Row: Task text + Assigned by/to + Done / Nudge button
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(entry.item.text)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(EaseTokens.ink)
                            .multilineTextAlignment(.leading)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(spacing: 4) {
                            Text(isAssignedToMe ? "Assigned by" : "Assigned to")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(EaseTokens.inkSecondary)
                            Text(isAssignedToMe ? entry.item.assignedBy : entry.item.owner)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(EaseTokens.lilacDeep)
                        }
                    }

                    Spacer(minLength: 8)

                    if isAssignedToMe {
                        Button {
                            withAnimation(EaseTokens.springAnimation) {
                                store.toggleActionItem(id: entry.item.id)
                            }
                        } label: {
                            Text("Done")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color(hex: 0x2E5C42))
                                .padding(.horizontal, 14)
                                .frame(minWidth: 68)
                                .frame(height: 32)
                                .background(Color(hex: 0xD8E8DF))
                                .clipShape(Capsule())
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            store.nudgeOwner(entry.item.owner)
                        } label: {
                            Text("Nudge")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(EaseTokens.lilacDeep)
                                .padding(.horizontal, 14)
                                .frame(minWidth: 68)
                                .frame(height: 32)
                                .background(Color(hex: 0xEAE3F2))
                                .clipShape(Capsule())
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 13)
            .background(Color(hex: 0xFAF6FE))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(EaseTokens.lilacDeep.opacity(0.14), lineWidth: 0.75)
            )
        }
        .buttonStyle(.plain)
    }

    private func isOverdue(_ item: ActionItem) -> Bool {
        item.dueLabel?.localizedCaseInsensitiveContains("overdue") == true
    }

    private func isDueSoon(_ item: ActionItem) -> Bool {
        guard let label = item.dueLabel?.lowercased() else { return false }
        return label.contains("today") || label.contains("tomorrow") || label.contains("soon")
    }

    private func bubbleActiveColor(for filter: DueFilter) -> Color {
        switch filter {
        case .all: return EaseTokens.lilacDeep
        case .overdue: return Color(hex: 0xB82824)
        case .dueSoon: return Color(hex: 0xC84316)
        }
    }
}

#Preview {
    NavigationStack {
        ActionItemsScreen(meetingId: nil)
            .environment(MeetreeStore())
    }
}

private struct ActionItemsGaugeCard: View {
    let doneCount: Int
    let totalCount: Int
    let progress: Double

    private var percentText: String {
        "\(Int((progress * 100).rounded()))%"
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                // Full Circle Progress Track
                Circle()
                    .stroke(
                        EaseTokens.lilacDeep.opacity(0.14),
                        style: StrokeStyle(lineWidth: 15, lineCap: .round)
                    )

                // Active Full Circle Progress Ring
                Circle()
                    .trim(from: 0, to: max(0.03, progress))
                    .stroke(
                        LinearGradient(
                            colors: [EaseTokens.lilacDeep, EaseTokens.coral],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 15, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(EaseTokens.springAnimation, value: progress)

                VStack(spacing: 3) {
                    Text(percentText)
                        .font(.system(size: 30, weight: .heavy).monospacedDigit())
                        .foregroundStyle(EaseTokens.ink)

                    Text("\(doneCount) of \(totalCount) done")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(EaseTokens.inkSecondary)
                }
            }
            .frame(width: 148, height: 148)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color(hex: 0xFAF6FE), Color(hex: 0xFFF7F3)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(EaseTokens.lilacDeep.opacity(0.16), lineWidth: 0.9)
        )
        .shadow(color: Color(hex: 0x9A55CF, alpha: 0.07), radius: 12, x: 0, y: 5)
    }
}

private struct PushTasksShareSheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let entries: [MeetreeStore.ActionItemEntry]
    @Binding var pushedAsana: Bool
    @Binding var pushedJira: Bool

    @State private var selectedTool: String = "Asana"
    @State private var selectedIds: Set<String> = []

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                VStack(spacing: 16) {
                    // Existing Asana & Jira Cards (unchanged look, tap selects destination)
                    HStack(spacing: 12) {
                        Button {
                            withAnimation(EaseTokens.springAnimation) {
                                selectedTool = "Asana"
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 14) {
                                HStack {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(.white)
                                            .frame(width: 38, height: 38)
                                        AsanaLogoMark(size: 20, color: Color(hex: 0xF06A6A))
                                    }
                                    Spacer()
                                    Image(systemName: selectedTool == "Asana" ? "checkmark.circle.fill" : "circle")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(selectedTool == "Asana" ? EaseTokens.ink : EaseTokens.inkSecondary.opacity(0.45))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Asana")
                                        .font(.headline.weight(.bold))
                                        .foregroundStyle(EaseTokens.ink)
                                    Text(pushedAsana ? "Synced" : (store.asanaConnected ? "Connected" : "Send tasks"))
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(EaseTokens.lilacGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .stroke(selectedTool == "Asana" ? EaseTokens.ink : Color.white.opacity(0.65), lineWidth: selectedTool == "Asana" ? 1.5 : 0.8)
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            withAnimation(EaseTokens.springAnimation) {
                                selectedTool = "Jira"
                            }
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Circle()
                                    .stroke(Color.white.opacity(0.18), lineWidth: 14)
                                    .frame(width: 72, height: 72)
                                    .offset(x: 20, y: -18)

                                VStack(alignment: .leading, spacing: 14) {
                                    HStack {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill(.white)
                                                .frame(width: 38, height: 38)
                                            JiraLogoMark(size: 20)
                                        }
                                        Spacer()
                                        Image(systemName: selectedTool == "Jira" ? "checkmark.circle.fill" : "circle")
                                            .font(.subheadline.weight(.bold))
                                            .foregroundStyle(.white.opacity(selectedTool == "Jira" ? 1.0 : 0.55))
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Jira")
                                            .font(.headline.weight(.bold))
                                            .foregroundStyle(.white)
                                        Text(pushedJira ? "Synced" : (store.jiraConnected ? "Connected" : "Create issues"))
                                            .font(.caption.weight(.medium))
                                            .foregroundStyle(Color.white.opacity(0.86))
                                    }
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .background(EaseTokens.coralBentoGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .stroke(selectedTool == "Jira" ? EaseTokens.ink : .clear, lineWidth: selectedTool == "Jira" ? 1.5 : 0)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 10)

                    // Selectable Tasks List below Asana & Jira
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            ForEach(Array(entries.enumerated()), id: \.element.id) { idx, entry in
                                let isSelected = selectedIds.contains(entry.item.id)
                                Button {
                                    withAnimation(EaseTokens.springAnimation) {
                                        if isSelected {
                                            selectedIds.remove(entry.item.id)
                                        } else {
                                            selectedIds.insert(entry.item.id)
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(isSelected ? EaseTokens.coral : EaseTokens.inkSecondary.opacity(0.45))

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.item.text)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(EaseTokens.ink)
                                                .multilineTextAlignment(.leading)

                                            Text(
                                                entry.item.dueLabel != nil
                                                    ? "\(entry.item.owner) · \(entry.item.dueLabel!)"
                                                    : entry.item.owner
                                            )
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                        }

                                        Spacer()
                                    }
                                    .padding(.horizontal, 15)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                if idx < entries.count - 1 {
                                    Divider().padding(.leading, 45)
                                }
                            }
                        }
                        .easeCard(cornerRadius: 20)
                    }

                    // Single "Send Task" Button
                    Button {
                        let count = selectedIds.count
                        guard count > 0 else { return }
                        withAnimation(EaseTokens.springAnimation) {
                            if selectedTool == "Asana" {
                                pushedAsana = true
                            } else {
                                pushedJira = true
                            }
                        }
                        dismiss()
                        store.showToast("Sent \(count) \(count == 1 ? "task" : "tasks") to \(selectedTool)")
                    } label: {
                        Text("Send Task")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(selectedIds.isEmpty ? EaseTokens.inkSecondary.opacity(0.35) : EaseTokens.ink)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedIds.isEmpty)
                    .padding(.bottom, 8)
                }
                .padding(.horizontal, 18)
            }
            .navigationTitle("Send Tasks")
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
                selectedIds = Set(entries.map { $0.item.id })
            }
        }
    }
}
