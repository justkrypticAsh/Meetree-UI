import SwiftUI

struct ActionItemsScreen: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.openURL) private var openURL
    let meetingId: String?

    @State private var segment: AssignmentSegment = .assignedToMe
    @State private var dueFilter: DueFilter = .all
    @State private var showPushSheet = false
    @State private var showAddTaskSheet = false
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
        case completed = "Completed"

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
        // Keep completed tasks visible in place under All so completing doesn't hide the row
        if segment == .assignedToMe {
            return allEntries.filter { $0.item.owner == store.profile.name }
        }
        return allEntries.filter { $0.item.owner != store.profile.name }
    }

    private var filteredEntries: [MeetreeStore.ActionItemEntry] {
        switch dueFilter {
        case .all:
            return segmentEntries
        case .overdue:
            return segmentEntries.filter { !$0.item.done && isOverdue($0.item) }
        case .dueSoon:
            return segmentEntries.filter { !$0.item.done && isDueSoon($0.item) }
        case .completed:
            return segmentEntries.filter { $0.item.done }
        }
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Top Circular Progress Gauge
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

                    // Bubble Filters (All, Overdue, Due Soon, Completed)
                    ScrollView(.horizontal, showsIndicators: false) {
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
                    }
                    .padding(.bottom, 14)

                    // Expandable Action Items List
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
                                ActionItemCardView(
                                    entry: entry,
                                    isAssignedToMe: segment == .assignedToMe,
                                    onToggleDone: {
                                        withAnimation(EaseTokens.springAnimation) {
                                            store.toggleActionItem(id: entry.item.id)
                                        }
                                    },
                                    onNudge: {
                                        store.nudgeOwner(entry.item.owner)
                                    },
                                    onViewDetails: {
                                        store.push(.taskDetail(meetingId: entry.meetingId, actionId: entry.item.id))
                                    }
                                )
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
            .sheet(isPresented: $showAddTaskSheet) {
                AddActionItemSheet(
                    defaultMeetingId: meetingId ?? store.meetings.first?.id ?? "",
                    defaultOwner: segment == .assignedToMe ? store.profile.name : (MeetreeStore.owners.first { $0 != store.profile.name } ?? store.profile.name)
                )
                .environment(store)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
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
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddTaskSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(EaseTokens.coralDeep)
                }
                .accessibilityLabel("Add new action item")
            }
        }
    }

    private var emptyMessage: String {
        switch dueFilter {
        case .all:
            return segment == .assignedToMe ? "No tasks assigned to you." : "No delegated tasks."
        case .overdue:
            return "No overdue tasks."
        case .dueSoon:
            return "No tasks due soon."
        case .completed:
            return "No completed tasks yet."
        }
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
        case .completed: return EaseTokens.green
        }
    }
}

struct ActionItemCardView: View {
    let entry: MeetreeStore.ActionItemEntry
    let isAssignedToMe: Bool
    let onToggleDone: () -> Void
    let onNudge: () -> Void
    let onViewDetails: () -> Void

    private var isOverdue: Bool {
        !entry.item.done && entry.item.dueLabel?.localizedCaseInsensitiveContains("overdue") == true
    }

    private var personName: String {
        isAssignedToMe ? entry.item.assignedBy : entry.item.owner
    }

    private var shortOwnerText: String {
        let prefix = isAssignedToMe ? "From" : "To"
        return "\(prefix) \(personName)"
    }

    private var personInitials: String {
        personName.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }

    private var statusBadgeBackground: Color {
        switch entry.item.status {
        case .pending: return Color.white.opacity(0.68)
        case .inProgress: return EaseTokens.amberSoft
        case .completed: return EaseTokens.greenSoft
        }
    }

    private var statusBadgeTextColor: Color {
        switch entry.item.status {
        case .pending: return Color(hex: 0x4B4453)
        case .inProgress: return EaseTokens.amber
        case .completed: return EaseTokens.green
        }
    }

    private var statusIconName: String {
        switch entry.item.status {
        case .pending: return "circle"
        case .inProgress: return "clock.arrow.circlepath"
        case .completed: return "checkmark.circle.fill"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Row 1: Strict left-aligned pills + flush-right disclosure chevron
            HStack(alignment: .center, spacing: 6) {
                if !isAssignedToMe {
                    // Assigned by me: always show task Status clearly on the card (no Important badge)
                    Label(entry.item.status.rawValue, systemImage: statusIconName)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(statusBadgeTextColor)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(statusBadgeBackground)
                        .clipShape(Capsule())
                } else if entry.item.done {
                    Label("Completed", systemImage: "checkmark.circle.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(EaseTokens.green)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(EaseTokens.greenSoft)
                        .clipShape(Capsule())
                } else if entry.item.inProgress {
                    Label("In Progress", systemImage: "clock.arrow.circlepath")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(EaseTokens.amber)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(EaseTokens.amberSoft)
                        .clipShape(Capsule())
                }

                if let due = entry.item.dueLabel, !due.isEmpty, !entry.item.done {
                    Label(due, systemImage: isOverdue ? "exclamationmark.circle.fill" : "calendar")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(isOverdue ? Color.white : Color(hex: 0x3D2C4D))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(isOverdue ? EaseTokens.red : Color.white.opacity(0.76))
                        .clipShape(Capsule())
                }

                if isAssignedToMe && entry.item.important && !entry.item.done {
                    Label("Important", systemImage: "flame.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(EaseTokens.coralDeep)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(EaseTokens.coralSoft)
                        .clipShape(Capsule())
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color(hex: 0x5B4B6B))
            }

            // Row 2: Crisp Task Title + Clear Source Meeting Context Line
            VStack(alignment: .leading, spacing: 5) {
                Text(entry.item.text)
                    .font(.headline.weight(.bold))
                    .tracking(-0.2)
                    .foregroundStyle(entry.item.done ? Color(hex: 0x5B4B6B) : EaseTokens.ink)
                    .strikethrough(entry.item.done)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 5) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 11, weight: .semibold))
                    Text(entry.meetingTitle)
                        .font(.caption.weight(.medium))
                        .lineLimit(1)
                }
                .foregroundStyle(Color(hex: 0x5B4B6B))
            }

            Rectangle()
                .fill(Color(hex: 0x111111, alpha: 0.08))
                .frame(height: 0.75)

            // Row 3: Strict Footer Alignment (Avatar + Owner left, Action pill right)
            HStack(alignment: .center, spacing: 10) {
                HStack(spacing: 7) {
                    Text(personInitials)
                        .font(.system(size: 9.5, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 22, height: 22)
                        .background(EaseTokens.ink)
                        .clipShape(Circle())

                    Text(shortOwnerText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(hex: 0x3A2F47))
                        .lineLimit(1)

                    if !entry.item.comments.isEmpty {
                        HStack(spacing: 3) {
                            Image(systemName: "bubble.left")
                                .font(.system(size: 10, weight: .semibold))
                            Text("\(entry.item.comments.count)")
                                .font(.caption2.weight(.bold).monospacedDigit())
                        }
                        .foregroundStyle(Color(hex: 0x5B4B6B))
                        .padding(.leading, 4)
                    }
                }

                Spacer(minLength: 8)

                if isAssignedToMe {
                    Button(action: onToggleDone) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(.white)
                                .frame(width: 18, height: 18)
                                .background(entry.item.done ? Color.white.opacity(0.28) : EaseTokens.green)
                                .clipShape(Circle())

                            Text(entry.item.done ? "Done" : "Mark Done")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(entry.item.done ? .white : EaseTokens.ink)
                        }
                        .padding(.leading, 7)
                        .padding(.trailing, 12)
                        .frame(height: 32)
                        .background(entry.item.done ? EaseTokens.green : Color.white)
                        .clipShape(Capsule())
                        .shadow(color: Color(hex: 0x9A55CF, alpha: 0.14), radius: 5, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(entry.item.done ? "Reopen \(entry.item.text)" : "Mark \(entry.item.text) as done")
                } else if !entry.item.done {
                    Button(action: onNudge) {
                        HStack(spacing: 5) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(EaseTokens.lilacDeep)
                            Text("Nudge")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(EaseTokens.ink)
                        }
                        .padding(.horizontal, 13)
                        .frame(height: 32)
                        .background(Color.white)
                        .clipShape(Capsule())
                        .shadow(color: Color(hex: 0x9A55CF, alpha: 0.14), radius: 5, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack(alignment: .topTrailing) {
                EaseTokens.lilacGradient

                Circle()
                    .stroke(Color.white.opacity(0.32), lineWidth: 16)
                    .frame(width: 96, height: 96)
                    .offset(x: 28, y: -28)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.70), lineWidth: 0.8)
        )
        .shadow(color: Color(hex: 0x9A55CF, alpha: 0.12), radius: 10, x: 0, y: 5)
        .contentShape(Rectangle())
        .onTapGesture(perform: onViewDetails)
    }
}

struct TaskDetailScreen: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    let meetingId: String
    let actionId: String

    @State private var isEditingTitle = false
    @State private var draftTitle = ""
    @State private var newComment = ""
    @State private var showDeleteConfirm = false
    @State private var remindedLocally = false

    private let dueOptions = ["None", "Due today", "Due tomorrow", "Due this week", "Overdue"]

    private var meeting: Meeting? {
        store.meeting(for: meetingId)
    }

    private var item: ActionItem? {
        meeting?.actionItems.first { $0.id == actionId }
    }

    private var thread: MeetingThread? {
        store.thread(for: meeting?.threadId)
    }

    private func isAssignedToMe(_ current: ActionItem) -> Bool {
        current.owner == store.profile.name
    }

    private func threadDotColor(for tone: ThreadTone) -> Color {
        switch tone {
        case .coral: return EaseTokens.coral
        case .lilac: return EaseTokens.lilacDeep
        case .ink: return EaseTokens.ink
        }
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            if let m = meeting, let current = item {
                let assignedToMe = isAssignedToMe(current)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Clean Editorial Task Title (no decorative floating pills)
                        VStack(alignment: .leading, spacing: 6) {
                            if isEditingTitle && !assignedToMe {
                                VStack(alignment: .leading, spacing: 10) {
                                    TextField("Task title", text: $draftTitle, axis: .vertical)
                                        .font(.title3.weight(.bold))
                                        .foregroundStyle(EaseTokens.ink)
                                        .padding(14)
                                        .background(EaseTokens.surface)
                                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(EaseTokens.border, lineWidth: 0.8))

                                    HStack(spacing: 10) {
                                        Button("Cancel") {
                                            withAnimation(EaseTokens.springAnimation) {
                                                isEditingTitle = false
                                            }
                                        }
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 8)
                                        .background(EaseTokens.surfaceMuted)
                                        .clipShape(Capsule())

                                        Button("Save") {
                                            store.updateActionItem(
                                                meetingId: meetingId,
                                                actionId: actionId,
                                                text: draftTitle,
                                                owner: current.owner,
                                                dueLabel: current.dueLabel,
                                                important: current.important
                                            )
                                            withAnimation(EaseTokens.springAnimation) {
                                                isEditingTitle = false
                                            }
                                        }
                                        .font(.footnote.weight(.bold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 8)
                                        .background(EaseTokens.ink)
                                        .clipShape(Capsule())
                                    }
                                }
                            } else {
                                Text(current.text)
                                    .font(.title2.weight(.bold))
                                    .tracking(-0.35)
                                    .foregroundStyle(current.done ? EaseTokens.inkSecondary : EaseTokens.ink)
                                    .strikethrough(current.done)
                                    .fixedSize(horizontal: false, vertical: true)

                                HStack(spacing: 6) {
                                    Text(assignedToMe ? "Assigned to you by \(current.assignedBy)" : "Assigned by you to \(current.owner)")
                                        .font(.subheadline)
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                        .lineLimit(1)

                                    if assignedToMe && current.important {
                                        Text("·")
                                            .font(.subheadline)
                                            .foregroundStyle(EaseTokens.inkTertiary)
                                        Text("Important")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(EaseTokens.coralDeep)
                                    }
                                }
                            }
                        }

                        // Native iOS Grouped Properties Table (no decorative icon boxes)
                        VStack(spacing: 0) {
                            // 1. Status Row
                            HStack(spacing: 12) {
                                Image(systemName: statusIcon(for: current.status))
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(statusColor(for: current.status))
                                    .frame(width: 26, alignment: .center)

                                Text("Status")
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.inkSecondary)

                                Spacer()

                                if assignedToMe {
                                    Menu {
                                        ForEach(ActionItemStatus.allCases) { st in
                                            Button {
                                                withAnimation(EaseTokens.springAnimation) {
                                                    store.setActionItemStatus(id: current.id, status: st)
                                                }
                                            } label: {
                                                if current.status == st {
                                                    Label(st.rawValue, systemImage: "checkmark")
                                                } else {
                                                    Text(st.rawValue)
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 5) {
                                            Text(current.status.rawValue)
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(statusColor(for: current.status))
                                            Image(systemName: "chevron.up.chevron.down")
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(EaseTokens.inkTertiary)
                                        }
                                    }
                                } else {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(statusColor(for: current.status))
                                            .frame(width: 7, height: 7)
                                        Text(current.status.rawValue)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(EaseTokens.ink)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)

                            Divider().padding(.leading, 54)

                            // 2. Assigned by / Assigned to Row
                            if assignedToMe {
                                HStack(spacing: 12) {
                                    Image(systemName: "person")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                        .frame(width: 26, alignment: .center)

                                    Text("Assigned by")
                                        .font(.subheadline)
                                        .foregroundStyle(EaseTokens.inkSecondary)

                                    Spacer()

                                    Text(current.assignedBy)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(EaseTokens.ink)
                                        .lineLimit(1)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 13)
                            } else {
                                HStack(spacing: 12) {
                                    Image(systemName: "person")
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                        .frame(width: 26, alignment: .center)

                                    Text("Assigned to")
                                        .font(.subheadline)
                                        .foregroundStyle(EaseTokens.inkSecondary)

                                    Spacer()

                                    Menu {
                                        ForEach(MeetreeStore.owners, id: \.self) { owner in
                                            Button {
                                                store.reassignActionItem(meetingId: meetingId, actionId: actionId, owner: owner)
                                            } label: {
                                                if current.owner == owner {
                                                    Label(owner == store.profile.name ? "Me (\(owner))" : owner, systemImage: "checkmark")
                                                } else {
                                                    Text(owner == store.profile.name ? "Me (\(owner))" : owner)
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 5) {
                                            Text(current.owner)
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(EaseTokens.ink)
                                                .lineLimit(1)
                                            Image(systemName: "chevron.up.chevron.down")
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(EaseTokens.inkTertiary)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 13)
                            }

                            Divider().padding(.leading, 54)

                            // 3. Due Date Row (Real iPhone Calendar App Logo)
                            HStack(spacing: 12) {
                                AppleCalendarLogoBadge(size: 26, dueLabel: current.dueLabel)

                                Text("Due date")
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.inkSecondary)

                                Spacer()

                                if assignedToMe {
                                    Text(current.dueLabel ?? "None")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(current.dueLabel == "Overdue" ? EaseTokens.red : EaseTokens.ink)
                                        .lineLimit(1)
                                } else {
                                    Menu {
                                        ForEach(dueOptions, id: \.self) { opt in
                                            Button {
                                                store.updateActionItem(
                                                    meetingId: meetingId,
                                                    actionId: actionId,
                                                    text: current.text,
                                                    owner: current.owner,
                                                    dueLabel: opt == "None" ? nil : opt,
                                                    important: current.important
                                                )
                                            } label: {
                                                if (current.dueLabel ?? "None") == opt {
                                                    Label(opt, systemImage: "checkmark")
                                                } else {
                                                    Text(opt)
                                                }
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 5) {
                                            Text(current.dueLabel ?? "None")
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(current.dueLabel == "Overdue" ? EaseTokens.red : EaseTokens.ink)
                                                .lineLimit(1)
                                            Image(systemName: "chevron.up.chevron.down")
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(EaseTokens.inkTertiary)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)

                            // 4. Priority Toggle (Only when Assigned by me)
                            if !assignedToMe {
                                Divider().padding(.leading, 54)

                                Toggle(
                                    isOn: Binding(
                                        get: { current.important },
                                        set: { newVal in
                                            store.updateActionItem(
                                                meetingId: meetingId,
                                                actionId: actionId,
                                                text: current.text,
                                                owner: current.owner,
                                                dueLabel: current.dueLabel,
                                                important: newVal
                                            )
                                        }
                                    )
                                ) {
                                    HStack(spacing: 12) {
                                        Image(systemName: current.important ? "flag.fill" : "flag")
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundStyle(current.important ? EaseTokens.coralDeep : EaseTokens.inkSecondary)
                                            .frame(width: 26, alignment: .center)

                                        Text("Important")
                                            .font(.subheadline)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }
                                }
                                .tint(EaseTokens.coral)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                            }
                        }
                        .easeCard(cornerRadius: 16)

                        // Existing Meeting Card (reused directly with taskContext labels & agenda dropdown)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("From Meeting")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(EaseTokens.inkSecondary)
                                .padding(.horizontal, 4)

                            MeetingCardView(
                                meeting: m,
                                showAgendaChevron: true,
                                displayMode: .taskContext
                            ) {
                                store.push(.minutes(meetingId: m.id))
                            }
                        }

                        // Role-Scoped Action Buttons
                        if assignedToMe {
                            VStack(spacing: 10) {
                                Button {
                                    withAnimation(EaseTokens.springAnimation) {
                                        remindedLocally = true
                                    }
                                    store.showToast("Added personal reminder")
                                    if let url = URL(string: "x-apple-reminderkit://") {
                                        openURL(url)
                                    }
                                } label: {
                                    Label(
                                        remindedLocally ? "Added to Apple Reminders" : "Remind Me on iPhone",
                                        systemImage: remindedLocally ? "checkmark.circle.fill" : "bell.badge"
                                    )
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(remindedLocally ? EaseTokens.green : EaseTokens.ink)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(remindedLocally ? EaseTokens.greenSoft : EaseTokens.surface)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(remindedLocally ? EaseTokens.green.opacity(0.25) : EaseTokens.border, lineWidth: 0.8)
                                    )
                                }
                                .buttonStyle(.plain)

                                Button {
                                    withAnimation(EaseTokens.springAnimation) {
                                        store.toggleActionItem(id: current.id)
                                    }
                                } label: {
                                    Label(
                                        current.done ? "Completed — Tap to Reopen" : "Mark as Completed",
                                        systemImage: current.done ? "arrow.uturn.backward.circle.fill" : "checkmark.circle.fill"
                                    )
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 48)
                                    .background(current.done ? EaseTokens.ink : EaseTokens.green)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        } else if !current.done {
                            Button {
                                store.nudgeOwner(current.owner)
                            } label: {
                                Label(
                                    "Nudge \(current.owner.split(separator: " ").first.map(String.init) ?? current.owner)",
                                    systemImage: "bell.fill"
                                )
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                .background(EaseTokens.ink)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }

                        // Open Comment Thread
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("Comments")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(EaseTokens.ink)

                                if !current.comments.isEmpty {
                                    Text("\(current.comments.count)")
                                        .font(.caption.weight(.bold).monospacedDigit())
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 2)
                                        .background(EaseTokens.surfaceMuted)
                                        .clipShape(Capsule())
                                }

                                Spacer()
                            }

                            if current.comments.isEmpty {
                                Text("No comments yet. Share an update or question below.")
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .padding(.vertical, 4)
                            } else {
                                VStack(spacing: 14) {
                                    ForEach(Array(current.comments.enumerated()), id: \.element.id) { idx, comment in
                                        HStack(alignment: .top, spacing: 11) {
                                            Text(initials(for: comment.author))
                                                .font(.caption2.weight(.bold))
                                                .foregroundStyle(.white)
                                                .frame(width: 30, height: 30)
                                                .background(EaseTokens.ink)
                                                .clipShape(Circle())

                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack(spacing: 6) {
                                                    Text(comment.author)
                                                        .font(.subheadline.weight(.semibold))
                                                        .foregroundStyle(EaseTokens.ink)
                                                    Text("· \(comment.timestamp)")
                                                        .font(.caption)
                                                        .foregroundStyle(EaseTokens.inkTertiary)
                                                }
                                                Text(comment.text)
                                                    .font(.subheadline)
                                                    .foregroundStyle(EaseTokens.ink.opacity(0.9))
                                                    .lineSpacing(3)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                            Spacer(minLength: 0)
                                        }

                                        if idx < current.comments.count - 1 {
                                            Divider().padding(.leading, 41)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
                .safeAreaInset(edge: .bottom) {
                    HStack(spacing: 10) {
                        TextField("Add a comment…", text: $newComment)
                            .font(.subheadline)
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            .background(EaseTokens.surface)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(EaseTokens.border, lineWidth: 0.8))

                        Button {
                            let trimmed = newComment.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            store.addComment(to: actionId, in: meetingId, text: trimmed)
                            newComment = ""
                        } label: {
                            Image(systemName: "arrow.up")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                                .background(newComment.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? EaseTokens.inkTertiary : EaseTokens.coralDeep)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial)
                }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button {
                                store.push(.minutes(meetingId: meetingId))
                            } label: {
                                Label("Open Meeting Minutes", systemImage: "doc.text")
                            }

                            if !assignedToMe {
                                Button {
                                    draftTitle = current.text
                                    withAnimation(EaseTokens.springAnimation) {
                                        isEditingTitle = true
                                    }
                                } label: {
                                    Label("Edit Task Title", systemImage: "pencil")
                                }

                                Divider()

                                Button(role: .destructive) {
                                    showDeleteConfirm = true
                                } label: {
                                    Label("Delete Task", systemImage: "trash")
                                }
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(EaseTokens.ink)
                        }
                    }
                }
            }
        }
        .navigationTitle("Task Details")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete this task?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete Task", role: .destructive) {
                store.deleteActionItem(meetingId: meetingId, actionId: actionId)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func statusIcon(for status: ActionItemStatus) -> String {
        switch status {
        case .pending: return "circle"
        case .inProgress: return "clock.arrow.circlepath"
        case .completed: return "checkmark.circle.fill"
        }
    }

    private func statusColor(for status: ActionItemStatus) -> Color {
        switch status {
        case .pending: return EaseTokens.inkSecondary
        case .inProgress: return EaseTokens.lilacDeep
        case .completed: return EaseTokens.green
        }
    }

    private func statusSoftColor(for status: ActionItemStatus) -> Color {
        switch status {
        case .pending: return EaseTokens.surfaceMuted
        case .inProgress: return EaseTokens.lilacSoft
        case .completed: return EaseTokens.greenSoft
        }
    }

    private func initials(for name: String) -> String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }
}

private struct AddActionItemSheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let defaultMeetingId: String
    let defaultOwner: String

    @State private var text = ""
    @State private var selectedMeetingId = ""
    @State private var selectedOwner = ""
    @State private var selectedDue = "Due tomorrow"
    @State private var isImportant = false

    private let dueOptions = ["None", "Due today", "Due tomorrow", "Due this week", "Overdue"]

    private var selectedMeetingTitle: String {
        store.meeting(for: selectedMeetingId)?.title ?? store.meetings.first?.title ?? "Select meeting"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        TextField("What needs to get done?", text: $text, axis: .vertical)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(EaseTokens.ink)
                            .lineLimit(1...4)
                            .padding(.horizontal, 4)
                            .padding(.top, 4)

                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                Image(systemName: "doc.text.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(EaseTokens.lilacDeep)
                                    .frame(width: 28, height: 28)
                                    .background(EaseTokens.lilacSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                Text("Meeting")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(EaseTokens.ink)

                                Spacer()

                                Menu {
                                    ForEach(store.meetings) { m in
                                        Button {
                                            selectedMeetingId = m.id
                                        } label: {
                                            if selectedMeetingId == m.id {
                                                Label(m.title, systemImage: "checkmark")
                                            } else {
                                                Text(m.title)
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(selectedMeetingTitle)
                                            .font(.subheadline.weight(.medium))
                                            .lineLimit(1)
                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.caption2.weight(.semibold))
                                    }
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)

                            Divider().padding(.leading, 54)

                            HStack(spacing: 12) {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(EaseTokens.green)
                                    .frame(width: 28, height: 28)
                                    .background(EaseTokens.greenSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                Text("Assign to")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(EaseTokens.ink)

                                Spacer()

                                Menu {
                                    ForEach(MeetreeStore.owners, id: \.self) { owner in
                                        Button {
                                            selectedOwner = owner
                                        } label: {
                                            if selectedOwner == owner {
                                                Label(owner == store.profile.name ? "Me (\(owner))" : owner, systemImage: "checkmark")
                                            } else {
                                                Text(owner == store.profile.name ? "Me (\(owner))" : owner)
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(selectedOwner == store.profile.name ? "Me" : selectedOwner)
                                            .font(.subheadline.weight(.medium))
                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.caption2.weight(.semibold))
                                    }
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)

                            Divider().padding(.leading, 54)

                            HStack(spacing: 12) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(EaseTokens.amber)
                                    .frame(width: 28, height: 28)
                                    .background(EaseTokens.amberSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                Text("Due")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(EaseTokens.ink)

                                Spacer()

                                Menu {
                                    ForEach(dueOptions, id: \.self) { option in
                                        Button {
                                            selectedDue = option
                                        } label: {
                                            if selectedDue == option {
                                                Label(option, systemImage: "checkmark")
                                            } else {
                                                Text(option)
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(selectedDue)
                                            .font(.subheadline.weight(.medium))
                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.caption2.weight(.semibold))
                                    }
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)

                            Divider().padding(.leading, 54)

                            Toggle(isOn: $isImportant) {
                                HStack(spacing: 12) {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(EaseTokens.coralDeep)
                                        .frame(width: 28, height: 28)
                                        .background(EaseTokens.coralSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                    Text("Important")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(EaseTokens.ink)
                                }
                            }
                            .tint(EaseTokens.coral)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                        }
                        .easeCard(cornerRadius: 22)

                        Button {
                            let targetId = selectedMeetingId.isEmpty ? (store.meetings.first?.id ?? "") : selectedMeetingId
                            store.addActionItem(
                                meetingId: targetId,
                                text: text,
                                owner: selectedOwner,
                                assignedBy: store.profile.name,
                                dueLabel: selectedDue == "None" ? nil : selectedDue,
                                important: isImportant
                            )
                            dismiss()
                        } label: {
                            Label("Add Action Item", systemImage: "plus.circle.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? AnyShapeStyle(EaseTokens.inkSecondary.opacity(0.35)) : AnyShapeStyle(EaseTokens.coralBentoGradient))
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("New Action Item")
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
                selectedMeetingId = defaultMeetingId.isEmpty ? (store.meetings.first?.id ?? "") : defaultMeetingId
                selectedOwner = defaultOwner
            }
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
                Circle()
                    .stroke(
                        EaseTokens.lilacDeep.opacity(0.14),
                        style: StrokeStyle(lineWidth: 15, lineCap: .round)
                    )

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
