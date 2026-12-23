import SwiftUI

private enum MeetingsFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case linked = "Linked"
    case standalone = "Standalone"

    var id: String { rawValue }
}

private enum MeetingsLayoutMode: String, CaseIterable, Identifiable {
    case cards = "Cards"
    case list = "List"
    case grid = "Grid"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .cards: return "rectangle.stack"
        case .list: return "list.bullet"
        case .grid: return "square.grid.2x2"
        }
    }
}

private enum MeetingsSortOrder: String, CaseIterable, Identifiable {
    case newest = "Newest First"
    case oldest = "Oldest First"
    case nameAZ = "Name (A–Z)"
    case mostMeetings = "Most Meetings"

    var id: String { rawValue }
}

struct ThreadsScreen: View {
    @Environment(MeetreeStore.self) private var store
    @State private var filter: MeetingsFilter = .all
    @State private var layoutMode: MeetingsLayoutMode = .cards
    @State private var sortOrder: MeetingsSortOrder = .newest
    @State private var expansionProgress: CGFloat = 0
    @State private var dragStartProgress: CGFloat? = nil
    @Namespace private var filterNS
    @Namespace private var layoutNS

    private var effectiveExpansionProgress: CGFloat {
        filter == .linked ? 1 : expansionProgress
    }

    private var isStackExpanded: Bool {
        effectiveExpansionProgress > 0.5
    }

    private var stackDragGesture: some Gesture {
        DragGesture(minimumDistance: 6)
            .onChanged { value in
                guard abs(value.translation.height) >= abs(value.translation.width) else { return }
                let start = dragStartProgress ?? expansionProgress
                if dragStartProgress == nil {
                    dragStartProgress = start
                }
                let delta = value.translation.height / 140.0
                expansionProgress = min(1, max(0, start + delta))
            }
            .onEnded { value in
                guard let start = dragStartProgress else { return }
                dragStartProgress = nil
                let predicted = start + (value.predictedEndTranslation.height / 140.0)
                let target: CGFloat = predicted > 0.35 ? 1 : 0
                withAnimation(.spring(response: 0.42, dampingFraction: 0.84)) {
                    expansionProgress = target
                }
            }
    }

    private var sortedActiveThreads: [MeetingThread] {
        let base = store.activeThreads
        switch sortOrder {
        case .newest:
            return base
        case .oldest:
            return base.reversed()
        case .nameAZ:
            return base.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .mostMeetings:
            return base.sorted { lhs, rhs in
                let lCount = store.meetings.filter { $0.threadId == lhs.id }.count
                let rCount = store.meetings.filter { $0.threadId == rhs.id }.count
                return lCount > rCount
            }
        }
    }

    private var sortedStandalone: [Meeting] {
        let base = store.standaloneMeetings
        switch sortOrder {
        case .newest, .mostMeetings:
            return base
        case .oldest:
            return base.reversed()
        case .nameAZ:
            return base.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }

    private var showLinked: Bool {
        filter == .all || filter == .linked
    }

    private var showStandalone: Bool {
        filter == .all || filter == .standalone
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Bubble Filters (All, Linked, Standalone)
                    HStack(spacing: 8) {
                        ForEach(MeetingsFilter.allCases) { item in
                            let active = filter == item
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    filter = item
                                }
                            } label: {
                                Text(item.rawValue)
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
                                                    .fill(EaseTokens.ink)
                                                    .matchedGeometryEffect(id: "meetingsFilter", in: filterNS)
                                            }
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                    .padding(.bottom, 16)

                    let active = sortedActiveThreads
                    let standalone = sortedStandalone

                    if showLinked {
                        HStack {
                            Text("Linked Meetings")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(EaseTokens.inkSecondary)

                            Spacer()

                            EaseChip(text: "\(active.count)", style: .muted)
                        }
                        .padding(.horizontal, 4)
                        .padding(.bottom, 10)

                        if active.isEmpty {
                            emptyCard("No linked meeting groups.")
                                .padding(.bottom, 22)
                        } else {
                            switch layoutMode {
                            case .cards:
                                linkedCardsDeck(active)
                            case .list:
                                linkedListView(active)
                                    .padding(.bottom, 22)
                            case .grid:
                                linkedGridView(active)
                                    .padding(.bottom, 22)
                            }
                        }
                    }

                    if showStandalone {
                        HStack {
                            Text("Standalone")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(EaseTokens.inkSecondary)
                            Spacer()
                            EaseChip(text: "\(standalone.count)", style: .muted)
                        }
                        .padding(.horizontal, 4)
                        .padding(.bottom, 10)

                        if standalone.isEmpty {
                            emptyCard("No standalone meetings.")
                        } else {
                            switch layoutMode {
                            case .cards:
                                VStack(spacing: 10) {
                                    ForEach(standalone) { m in
                                        SwipeToDeleteRow {
                                            withAnimation(EaseTokens.springAnimation) {
                                                store.deleteMeeting(id: m.id)
                                            }
                                        } content: {
                                            MeetingCardView(meeting: m) {
                                                store.push(.minutes(meetingId: m.id))
                                            }
                                        }
                                        .matchedGeometryEffect(id: "meeting-\(m.id)", in: layoutNS)
                                    }
                                }
                            case .list:
                                standaloneListView(standalone)
                            case .grid:
                                standaloneGridView(standalone)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 96)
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
        .navigationTitle("Meetings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Section("View") {
                        ForEach(MeetingsLayoutMode.allCases) { mode in
                            Button {
                                withAnimation(.spring(response: 0.46, dampingFraction: 0.84)) {
                                    layoutMode = mode
                                }
                            } label: {
                                if layoutMode == mode {
                                    Label(mode.rawValue, systemImage: "checkmark")
                                } else {
                                    Label(mode.rawValue, systemImage: mode.icon)
                                }
                            }
                        }
                    }

                    Section("Sort By") {
                        ForEach(MeetingsSortOrder.allCases) { order in
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    sortOrder = order
                                }
                            } label: {
                                if sortOrder == order {
                                    Label(order.rawValue, systemImage: "checkmark")
                                } else {
                                    Text(order.rawValue)
                                }
                            }
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(EaseTokens.ink)
                }
                .accessibilityLabel("View and sort options")
            }
        }
    }

    // MARK: - Cards (Default Deck)

    @ViewBuilder
    private func linkedCardsDeck(_ active: [MeetingThread]) -> some View {
        let progress = effectiveExpansionProgress
        let allowCollapse = filter != .linked

        VStack(spacing: -18 + (30 * progress)) {
            ForEach(Array(active.enumerated()), id: \.element.id) { idx, thread in
                let linked = store.meetings.filter { $0.threadId == thread.id }
                SwipeToDeleteRow(enabled: isStackExpanded) {
                    withAnimation(EaseTokens.springAnimation) {
                        store.deleteThread(id: thread.id)
                    }
                } content: {
                    ThreadDeckCardView(
                        thread: thread,
                        meetingCount: linked.count,
                        latestMeetingTitle: linked.first?.title,
                        index: idx,
                        expansionProgress: progress
                    ) {
                        if !isStackExpanded && allowCollapse {
                            withAnimation(.spring(response: 0.44, dampingFraction: 0.84)) {
                                expansionProgress = 1
                            }
                        } else {
                            store.push(.threadDetail(threadId: thread.id))
                        }
                    }
                }
                .matchedGeometryEffect(id: "thread-\(thread.id)", in: layoutNS)
                .zIndex(Double(idx + 1))
            }
        }
        .simultaneousGesture(allowCollapse ? stackDragGesture : nil)

        if allowCollapse {
            HStack {
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.44, dampingFraction: 0.84)) {
                        expansionProgress = isStackExpanded ? 0 : 1
                    }
                } label: {
                    Image(systemName: isStackExpanded ? "chevron.up" : "chevron.down")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(EaseTokens.inkSecondary)
                        .frame(width: 52, height: 30)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .simultaneousGesture(stackDragGesture)
                .accessibilityLabel(isStackExpanded ? "Collapse linked meetings" : "Expand linked meetings")
                Spacer()
            }
            .padding(.top, 6)
            .padding(.bottom, 18)
        } else {
            Spacer().frame(height: 18)
        }
    }

    // MARK: - List View

    private func linkedListView(_ active: [MeetingThread]) -> some View {
        VStack(spacing: 8) {
            ForEach(Array(active.enumerated()), id: \.element.id) { idx, thread in
                let linked = store.meetings.filter { $0.threadId == thread.id }
                let isCoral = idx.isMultiple(of: 2)

                SwipeToDeleteRow {
                    withAnimation(EaseTokens.springAnimation) {
                        store.deleteThread(id: thread.id)
                    }
                } content: {
                    Button {
                        store.push(.threadDetail(threadId: thread.id))
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "rectangle.stack.fill")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(isCoral ? EaseTokens.coralDeep : EaseTokens.lilacDeep)
                                .frame(width: 36, height: 36)
                                .background(isCoral ? EaseTokens.coralSoft : EaseTokens.lilacSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(thread.name)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(EaseTokens.ink)
                                    .lineLimit(1)

                                Text("\(linked.count) meetings · \(thread.lastDate)")
                                    .font(.caption)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(EaseTokens.inkTertiary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .easeCard(cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }
                .matchedGeometryEffect(id: "thread-\(thread.id)", in: layoutNS)
            }
        }
    }

    private func standaloneListView(_ standalone: [Meeting]) -> some View {
        VStack(spacing: 8) {
            ForEach(standalone) { m in
                SwipeToDeleteRow {
                    withAnimation(EaseTokens.springAnimation) {
                        store.deleteMeeting(id: m.id)
                    }
                } content: {
                    Button {
                        store.push(.minutes(meetingId: m.id))
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "waveform")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(Color(hex: 0x571434))
                                .frame(width: 36, height: 36)
                                .background(Color(hex: 0xF3E2EA))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(m.title)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(EaseTokens.ink)
                                    .lineLimit(1)

                                Text(m.participants.isEmpty
                                     ? m.date.replacingOccurrences(of: ", ", with: " · ")
                                     : "\(m.date.replacingOccurrences(of: ", ", with: " · ")) · \(m.participants.count) \(m.participants.count == 1 ? "Member" : "Members")")
                                    .font(.caption)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .lineLimit(1)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(EaseTokens.inkTertiary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .easeCard(cornerRadius: 16)
                    }
                    .buttonStyle(.plain)
                }
                .matchedGeometryEffect(id: "meeting-\(m.id)", in: layoutNS)
            }
        }
    }

    // MARK: - Grid View

    private func linkedGridView(_ active: [MeetingThread]) -> some View {
        let cols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
        return LazyVGrid(columns: cols, spacing: 10) {
            ForEach(Array(active.enumerated()), id: \.element.id) { idx, thread in
                let linked = store.meetings.filter { $0.threadId == thread.id }
                let isCoral = idx.isMultiple(of: 2)

                Button {
                    store.push(.threadDetail(threadId: thread.id))
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("\(linked.count) \(linked.count == 1 ? "Meeting" : "Meetings")")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(isCoral ? .white : Color(hex: 0x522882))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(isCoral ? Color.white.opacity(0.24) : Color.white.opacity(0.68))
                                .clipShape(Capsule())
                            Spacer()
                        }

                        Spacer(minLength: 4)

                        Text(thread.name)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(isCoral ? .white : EaseTokens.ink)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)

                        Text(thread.lastDate)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(isCoral ? Color.white.opacity(0.85) : EaseTokens.inkSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, minHeight: 122, alignment: .topLeading)
                    .background(alignment: .topTrailing) {
                        ZStack(alignment: .topTrailing) {
                            isCoral
                                ? LinearGradient(colors: [Color(hex: 0xCE4E24), Color(hex: 0xEA7B52)], startPoint: .top, endPoint: .bottom)
                                : LinearGradient(colors: [Color(hex: 0xF3E2FF), Color(hex: 0xE6C6FA)], startPoint: .topLeading, endPoint: .bottomTrailing)

                            Circle()
                                .stroke(isCoral ? Color.white.opacity(0.14) : Color(hex: 0x7A3EB8, alpha: 0.10), lineWidth: 14)
                                .frame(width: 90, height: 90)
                                .offset(x: 28, y: -28)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(.plain)
                .matchedGeometryEffect(id: "thread-\(thread.id)", in: layoutNS)
                .contextMenu {
                    Button(role: .destructive) {
                        withAnimation(EaseTokens.springAnimation) {
                            store.deleteThread(id: thread.id)
                        }
                    } label: {
                        Label("Delete Group", systemImage: "trash")
                    }
                }
            }
        }
    }

    private func standaloneGridView(_ standalone: [Meeting]) -> some View {
        let cols = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]
        return LazyVGrid(columns: cols, spacing: 10) {
            ForEach(standalone) { m in
                Button {
                    store.push(.minutes(meetingId: m.id))
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(m.date.replacingOccurrences(of: ", ", with: " · "))
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.white.opacity(0.14))
                            .clipShape(Capsule())
                            .lineLimit(1)

                        Spacer(minLength: 4)

                        Text(m.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)

                        HStack(spacing: 6) {
                            if m.participants.isEmpty {
                                Text("Add participants")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(Color.white.opacity(0.84))
                            } else {
                                AvatarStack(participants: m.participants, borderColor: Color(hex: 0x52122F))
                                Text("\(m.participants.count)")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(Color.white.opacity(0.84))
                            }
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
                    .background(alignment: .topTrailing) {
                        ZStack(alignment: .topTrailing) {
                            LinearGradient(
                                stops: [
                                    .init(color: Color(hex: 0x450C26, alpha: 0.96), location: 0.0),
                                    .init(color: Color(hex: 0x52122F, alpha: 0.88), location: 0.50),
                                    .init(color: Color(hex: 0x5E1738, alpha: 0.80), location: 1.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )

                            Circle()
                                .stroke(Color.white.opacity(0.12), lineWidth: 14)
                                .frame(width: 90, height: 90)
                                .offset(x: 28, y: -28)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .shadow(color: Color(hex: 0x2B0C1B, alpha: 0.14), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(.plain)
                .matchedGeometryEffect(id: "meeting-\(m.id)", in: layoutNS)
                .contextMenu {
                    Button(role: .destructive) {
                        withAnimation(EaseTokens.springAnimation) {
                            store.deleteMeeting(id: m.id)
                        }
                    } label: {
                        Label("Delete Meeting", systemImage: "trash")
                    }
                }
            }
        }
    }

    private func emptyCard(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(EaseTokens.inkSecondary)
            Spacer()
        }
        .padding(15)
        .easeCard()
    }
}

private struct SwipeToDeleteRow<Content: View>: View {
    var enabled: Bool = true
    let onDelete: () -> Void
    @ViewBuilder let content: Content

    @State private var offsetX: CGFloat = 0
    @State private var isDraggingHorizontally = false

    private let revealWidth: CGFloat = 82

    var body: some View {
        ZStack(alignment: .trailing) {
            if offsetX < -4 {
                Button(role: .destructive) {
                    withAnimation(EaseTokens.springAnimation) {
                        offsetX = 0
                    }
                    onDelete()
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "trash.fill")
                            .font(.subheadline.weight(.bold))
                        Text("Delete")
                            .font(.caption2.weight(.bold))
                    }
                    .foregroundStyle(.white)
                    .frame(width: max(0, -offsetX - 8))
                    .frame(maxHeight: .infinity)
                    .background(EaseTokens.red)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
                .transition(.opacity)
            }

            content
                .offset(x: offsetX)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 18)
                        .onChanged { value in
                            guard enabled else { return }
                            if !isDraggingHorizontally {
                                guard abs(value.translation.width) > abs(value.translation.height) * 1.25 else {
                                    return
                                }
                                isDraggingHorizontally = true
                            }
                            let next = min(0, max(-130, value.translation.width))
                            offsetX = next
                        }
                        .onEnded { value in
                            guard isDraggingHorizontally else { return }
                            isDraggingHorizontally = false
                            withAnimation(EaseTokens.springAnimation) {
                                if value.translation.width < -115 {
                                    offsetX = 0
                                    onDelete()
                                } else if value.translation.width < -44 {
                                    offsetX = -revealWidth
                                } else {
                                    offsetX = 0
                                }
                            }
                        }
                )
        }
    }
}

struct MeetingCardView: View {
    let meeting: Meeting
    var cardOpacity: Double = 1.0
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(meeting.date.replacingOccurrences(of: ", ", with: " · "))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3.5)
                        .background(Color.white.opacity(0.14))
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.6)
                        )
                        .padding(.bottom, 7)

                    Text(meeting.title)
                        .font(.headline.weight(.bold))
                        .tracking(-0.3)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    HStack(spacing: 8) {
                        if meeting.participants.isEmpty {
                            Text("Add participants")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Color.white.opacity(0.86))
                        } else {
                            AvatarStack(
                                participants: meeting.participants,
                                borderColor: Color(hex: 0x3D1528)
                            )
                            Text("\(meeting.participants.count) \(meeting.participants.count == 1 ? "Member" : "Members")")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Color.white.opacity(0.86))
                        }
                    }
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.white.opacity(0.78))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .frame(height: 108, alignment: .center)
            .background(alignment: .topTrailing) {
                ZStack(alignment: .topTrailing) {
                    LinearGradient(
                        stops: [
                            .init(color: Color(hex: 0x450C26, alpha: 0.96 * cardOpacity), location: 0.0),
                            .init(color: Color(hex: 0x52122F, alpha: 0.88 * cardOpacity), location: 0.50),
                            .init(color: Color(hex: 0x5E1738, alpha: 0.80 * cardOpacity), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    Circle()
                        .stroke(Color.white.opacity(0.12), lineWidth: 18)
                        .frame(width: 112, height: 112)
                        .offset(x: 34, y: -34)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.24), Color.white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
            .shadow(color: Color(hex: 0x2B0C1B, alpha: 0.12), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        ThreadsScreen()
            .environment(MeetreeStore())
    }
}
