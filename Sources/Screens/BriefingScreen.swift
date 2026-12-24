import SwiftUI

struct BriefingScreen: View {
    @Environment(MeetreeStore.self) private var store
    @State private var ringBreathing = false
    @State private var taskSegment: TaskSegment = .assignedToYou

    private enum TaskSegment: String, CaseIterable {
        case assignedToYou = "Assigned to me"
        case assignedByYou = "Assigned by me"
    }

    private var todayList: [ScheduledMeeting] {
        store.scheduled.filter { $0.dateKey == MeetreeStore.todayKey }
    }

    private var openItems: [MeetreeStore.ActionItemEntry] {
        store.openActionItems
    }

    private var assignedToMe: [MeetreeStore.ActionItemEntry] {
        store.meetings.flatMap { m in
            m.actionItems
                .filter { $0.important && $0.owner == store.profile.name }
                .map { MeetreeStore.ActionItemEntry(item: $0, meetingId: m.id, meetingTitle: m.title) }
        }
    }

    private var assignedByMe: [MeetreeStore.ActionItemEntry] {
        store.meetings.flatMap { m in
            m.actionItems
                .filter { $0.important && $0.owner != store.profile.name }
                .map { MeetreeStore.ActionItemEntry(item: $0, meetingId: m.id, meetingTitle: m.title) }
        }
    }

    private var totalImportantOpenCount: Int {
        assignedToMe.filter { !$0.item.done }.count + assignedByMe.filter { !$0.item.done }.count
    }

    private var totalTasksCount: Int {
        store.meetings.reduce(0) { $0 + $1.actionItems.count }
    }

    private var completedTasksCount: Int {
        store.meetings.reduce(0) { acc, m in
            acc + m.actionItems.filter(\.done).count
        }
    }

    private var completionProgress: Double {
        guard totalTasksCount > 0 else { return 0 }
        return Double(completedTasksCount) / Double(totalTasksCount)
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Inline Top Header: App Name ("Mee" + baseline-aligned Tree Icon) + Profile Avatar
                    HStack(alignment: .center) {
                        HStack(alignment: .lastTextBaseline, spacing: 1) {
                            Text("Mee")
                                .font(.system(size: 34, weight: .heavy))
                                .tracking(-1.3)
                                .foregroundStyle(EaseTokens.ink)

                            Image("MeetreeTreeIcon")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 42)
                                .alignmentGuide(.lastTextBaseline) { d in
                                    d[.bottom] - 1
                                }
                        }
                        .accessibilityLabel("Meetree")

                        Spacer()

                        Button {
                            store.push(.profile)
                        } label: {
                            Text(store.profile.initials)
                                .font(.footnote.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 40, height: 40)
                                .background(EaseTokens.ink)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                .shadow(color: Color(hex: 0x111111, alpha: 0.08), radius: 6, x: 0, y: 2)
                        }
                        .accessibilityLabel("Profile (\(store.profile.name))")
                    }
                    .padding(.horizontal, 4)
                    .padding(.top, 8)
                    .padding(.bottom, 16)

                    // 2-Pill Quick Action Bar (Schedule & Meetings)
                    GlassEffectContainer(spacing: 10) {
                        HStack(spacing: 10) {
                            Button {
                                store.push(.calendar)
                            } label: {
                                Label("Schedule", systemImage: "calendar")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.ink)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .glassEffect(.regular.interactive(), in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button {
                                store.push(.threads)
                            } label: {
                                Label("Meetings", systemImage: "rectangle.stack.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.ink)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 44)
                                    .glassEffect(.regular.interactive(), in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 12)

                    // Compact 2-Column Bento Hero Grid
                    HStack(alignment: .top, spacing: 8) {
                        Button {
                            store.activeSheet = .newMeeting
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Circle()
                                    .stroke(Color.white.opacity(0.14), lineWidth: 18)
                                    .frame(width: 112, height: 112)
                                    .scaleEffect(ringBreathing ? 1.05 : 0.96)
                                    .offset(x: 34, y: -34)

                                VStack(alignment: .leading) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 28, weight: .semibold))
                                        .foregroundStyle(.white.opacity(0.92))

                                    Spacer()

                                    Text("Plan a\nmeeting")
                                        .font(.title3.weight(.heavy))
                                        .tracking(-0.5)
                                        .lineSpacing(1)
                                        .foregroundStyle(.white)

                                    Text("Record, schedule or import")
                                        .font(.caption)
                                        .foregroundStyle(Color.white.opacity(0.86))
                                        .padding(.top, 2)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 16)
                                .frame(maxWidth: .infinity, minHeight: 192, alignment: .leading)
                            }
                            .background(EaseTokens.coralBentoGradient)
                            .clipShape(RoundedRectangle(cornerRadius: EaseTokens.radiusBento, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: EaseTokens.radiusBento, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.34), lineWidth: 0.8)
                            )
                            .shadow(color: Color(hex: 0xFF622B, alpha: 0.24), radius: 12, x: 0, y: 6)
                        }
                        .buttonStyle(.plain)

                        VStack(spacing: 8) {
                            Button {
                                store.push(.actionItems(meetingId: nil))
                            } label: {
                                VStack(alignment: .leading) {
                                    HStack {
                                        Text("\(openItems.count) open")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 4)
                                            .background(Color(hex: 0x111111, alpha: 0.08))
                                            .clipShape(Capsule())

                                        Spacer()

                                        ZStack {
                                            Circle()
                                                .fill(Color.white.opacity(0.84))
                                            Circle()
                                                .stroke(Color(hex: 0x111111, alpha: 0.08), lineWidth: 2.5)
                                            Circle()
                                                .trim(from: 0, to: max(0.06, completionProgress))
                                                .stroke(EaseTokens.lilacDeep, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                                                .rotationEffect(.degrees(-90))
                                            Image(systemName: "checklist")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundStyle(EaseTokens.lilacDeep)
                                        }
                                        .frame(width: 28, height: 28)
                                        .animation(EaseTokens.springAnimation, value: completionProgress)
                                    }

                                    Spacer()

                                    Text("Action items")
                                        .font(.headline.weight(.heavy))
                                        .tracking(-0.4)
                                        .foregroundStyle(EaseTokens.ink)

                                    Text("Review & manage")
                                        .font(.caption)
                                        .foregroundStyle(Color(hex: 0x4B4453))
                                        .padding(.top, 1)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                                .frame(maxWidth: .infinity, minHeight: 130, alignment: .leading)
                                .background(EaseTokens.lilacGradient)
                                .clipShape(RoundedRectangle(cornerRadius: EaseTokens.radiusBento, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: EaseTokens.radiusBento, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.70), lineWidth: 0.8)
                                )
                                .shadow(color: Color(hex: 0x9A55CF, alpha: 0.12), radius: 10, x: 0, y: 5)
                            }
                            .buttonStyle(.plain)

                            // Compact Record Button
                            Button {
                                store.startRecording(title: "Live Session")
                            } label: {
                                HStack(spacing: 8) {
                                    Circle()
                                        .fill(Color(hex: 0xFF5733))
                                        .frame(width: 8, height: 8)
                                        .shadow(color: Color(hex: 0xFF5733, alpha: 0.55), radius: 4)
                                        .scaleEffect(ringBreathing ? 1.15 : 0.92)

                                    Text("Record")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.white)

                                    Image(systemName: "mic.fill")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(Color.white.opacity(0.72))
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 54)
                                .background(EaseTokens.smokedPillGradient)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.5))
                                .shadow(color: Color(hex: 0x111111, alpha: 0.18), radius: 10, x: 0, y: 6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 20)

                    // Up Next Card
                    if let next = todayList.first {
                        SectionHeaderRow(
                            title: "Up next",
                            trailingText: "\(todayList.count) upcoming",
                            trailingColor: EaseTokens.coral
                        )

                        UpNextCardView(
                            meeting: next,
                            threadName: store.thread(for: next.threadId)?.name ?? "Standalone"
                        ) {
                            store.startScheduled(next.id)
                        }
                        .padding(.bottom, 20)
                    }

                    // Important Tasks (Priority-only important & incomplete tasks)
                    SectionHeaderRow(
                        title: "Important tasks",
                        trailingText: totalImportantOpenCount > 0 ? "\(totalImportantOpenCount) open" : nil,
                        trailingColor: EaseTokens.coralDeep
                    )

                    Picker("Task Assignment", selection: $taskSegment) {
                        ForEach(TaskSegment.allCases, id: \.self) { segment in
                            Text(segment.rawValue).tag(segment)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.bottom, 10)

                    if taskSegment == .assignedToYou {
                        TaskGroupCard(
                            entries: Array(assignedToMe.prefix(2)),
                            emptyText: "No important tasks pending for you.",
                            mode: .assignedToYou,
                            onDone: { id in
                                withAnimation(EaseTokens.springAnimation) {
                                    store.toggleActionItem(id: id)
                                }
                            },
                            onNudge: { owner in
                                store.nudgeOwner(owner)
                            },
                            onViewDetails: { entry in
                                store.push(.taskDetail(meetingId: entry.meetingId, actionId: entry.item.id))
                            }
                        )
                        .padding(.bottom, 20)
                    } else {
                        TaskGroupCard(
                            entries: Array(assignedByMe.prefix(2)),
                            emptyText: "No important delegated tasks pending.",
                            mode: .assignedByYou,
                            onDone: { id in
                                withAnimation(EaseTokens.springAnimation) {
                                    store.toggleActionItem(id: id)
                                }
                            },
                            onNudge: { owner in
                                store.nudgeOwner(owner)
                            },
                            onViewDetails: { entry in
                                store.push(.taskDetail(meetingId: entry.meetingId, actionId: entry.item.id))
                            }
                        )
                        .padding(.bottom, 20)
                    }

                    // What Changed (Haptic-inspired clean white cards with vivid squircle icon tiles)
                    SectionHeaderRow(title: "What changed", showsChevron: true) {
                        store.push(.threads)
                    }

                    VStack(spacing: 12) {
                        ForEach(Array(store.changes.enumerated()), id: \.element.id) { idx, change in
                            let meeting = store.meeting(for: change.meetingId)
                            let meetingTitle = meeting?.title ?? "Meeting"
                            let isFirst = idx.isMultiple(of: 2)
                            let tileColor = isFirst ? EaseTokens.coral : EaseTokens.lilacDeep
                            let categoryLabel = isFirst ? "FLOW UPDATED" : "TERMS REVISED"
                            let iconName = isFirst ? "arrow.triangle.2.circlepath" : "chart.line.uptrend.xyaxis"

                            Button {
                                store.push(.minutes(meetingId: change.meetingId))
                            } label: {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack(alignment: .center, spacing: 12) {
                                        Image(systemName: iconName)
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundStyle(.white)
                                            .frame(width: 40, height: 40)
                                            .background(tileColor)
                                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(categoryLabel)
                                                .font(.system(size: 10, weight: .bold))
                                                .tracking(0.6)
                                                .foregroundStyle(tileColor)

                                            Text(meetingTitle)
                                                .font(.subheadline.weight(.bold))
                                                .foregroundStyle(EaseTokens.ink)
                                                .lineLimit(1)
                                        }

                                        Spacer(minLength: 6)

                                        Text(change.time)
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 4)
                                            .background(EaseTokens.surfaceMuted)
                                            .clipShape(Capsule())
                                    }

                                    Text(change.text)
                                        .font(.subheadline)
                                        .foregroundStyle(EaseTokens.ink.opacity(0.86))
                                        .multilineTextAlignment(.leading)
                                        .lineSpacing(3)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .easeCard(cornerRadius: 22)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 16)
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
        .onAppear {
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                ringBreathing = true
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct TaskGroupCard: View {
    enum Mode {
        case assignedToYou
        case assignedByYou
    }

    let entries: [MeetreeStore.ActionItemEntry]
    let emptyText: String
    let mode: Mode
    let onDone: (String) -> Void
    let onNudge: (String) -> Void
    let onViewDetails: (MeetreeStore.ActionItemEntry) -> Void

    var body: some View {
        VStack(spacing: 10) {
            if entries.isEmpty {
                HStack(spacing: 12) {
                    MeetreeMascotView(pose: .empty, size: 44, style: .float)
                    Text(emptyText)
                        .font(.subheadline)
                        .foregroundStyle(EaseTokens.inkSecondary)
                    Spacer()
                }
                .padding(14)
                .easeCard()
            } else {
                ForEach(entries) { entry in
                    ActionItemCardView(
                        entry: entry,
                        isAssignedToMe: mode == .assignedToYou,
                        onToggleDone: { onDone(entry.item.id) },
                        onNudge: { onNudge(entry.item.owner) },
                        onViewDetails: { onViewDetails(entry) }
                    )
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        BriefingScreen()
            .environment(MeetreeStore())
    }
}
