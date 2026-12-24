import SwiftUI

struct NewMeetingSheetView: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var agenda = ""
    @State private var venue = ""
    @State private var meetingDate = Date()
    @State private var selectedThreadId: String = ""
    @State private var selectedDomain: String = "General"
    @State private var members: [String] = ["Aarav Sharma", "Priya Nair"]

    private var selectedThreadName: String {
        store.threads.first { $0.id == selectedThreadId }?.name ?? "None"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Airy Borderless Title
                        TextField("Meeting title", text: $title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(EaseTokens.ink)
                            .padding(.horizontal, 4)
                            .padding(.top, 4)

                        // Card 1: Agenda, Date & Time, Venue
                        VStack(spacing: 0) {
                            AgendaInputRow(agenda: $agenda)

                            Divider().padding(.leading, 54)

                            DateTimePickerRow(meetingDate: $meetingDate)

                            Divider().padding(.leading, 54)

                            VenuePickerRow(venue: $venue)
                        }
                        .easeCard(cornerRadius: 22)

                        // Card 2: Link to, Domain & Participants (Participants layout unchanged)
                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                Image(systemName: "folder.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(EaseTokens.green)
                                    .frame(width: 28, height: 28)
                                    .background(EaseTokens.greenSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                Text("Link to")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(EaseTokens.ink)

                                Spacer()

                                Menu {
                                    Button {
                                        selectedThreadId = ""
                                        syncMembersForThread("")
                                    } label: {
                                        if selectedThreadId.isEmpty {
                                            Label("None", systemImage: "checkmark")
                                        } else {
                                            Text("None")
                                        }
                                    }

                                    ForEach(store.threads) { thread in
                                        Button {
                                            selectedThreadId = thread.id
                                            syncMembersForThread(thread.id)
                                        } label: {
                                            if selectedThreadId == thread.id {
                                                Label(thread.name, systemImage: "checkmark")
                                            } else {
                                                Text(thread.name)
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(selectedThreadName)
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

                            DomainPickerRow(selectedDomain: $selectedDomain)

                            Divider().padding(.leading, 54)

                            NavigationLink {
                                ContactsPickerView(selectedMembers: $members)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(EaseTokens.lilacDeep)
                                        .frame(width: 28, height: 28)
                                        .background(EaseTokens.lilacSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                    AvatarStack(participants: members, borderColor: EaseTokens.surface)

                                    Text(membersSummary)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                        .lineLimit(1)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkTertiary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .easeCard(cornerRadius: 22)

                        // Balanced Side-by-Side CTAs: Start Now & Schedule
                        HStack(spacing: 10) {
                            Button {
                                let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
                                dismiss()
                                store.startRecording(
                                    title: trimmed.isEmpty ? "Live Meeting" : trimmed,
                                    agenda: agenda,
                                    venue: venue,
                                    domain: selectedDomain,
                                    threadId: selectedThreadId.isEmpty ? nil : selectedThreadId,
                                    participants: members
                                )
                            } label: {
                                Label("Start Now", systemImage: "mic.fill")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(EaseTokens.coralBentoGradient)
                                    .clipShape(Capsule())
                                    .shadow(color: Color(hex: 0xFF622B, alpha: 0.24), radius: 10, x: 0, y: 4)
                            }
                            .buttonStyle(.plain)

                            Button {
                                let key = dateKey(for: meetingDate)
                                let timeStr = meetingDate.formatted(.dateTime.hour().minute())
                                store.addScheduledMeeting(
                                    title: title,
                                    agenda: agenda,
                                    venue: venue,
                                    domain: selectedDomain,
                                    dateKey: key,
                                    time: timeStr,
                                    threadId: selectedThreadId.isEmpty ? nil : selectedThreadId,
                                    participants: members
                                )
                                store.selectedDateKey = key
                                dismiss()
                            } label: {
                                Label("Schedule", systemImage: "calendar.badge.plus")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(EaseTokens.smokedPillGradient)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        // OR Divider
                        HStack(spacing: 12) {
                            Rectangle()
                                .fill(EaseTokens.border)
                                .frame(height: 1)
                            Text("OR")
                                .font(.caption2.weight(.bold))
                                .tracking(1.2)
                                .foregroundStyle(EaseTokens.inkTertiary)
                            Rectangle()
                                .fill(EaseTokens.border)
                                .frame(height: 1)
                        }

                        // Native iOS Dropdown for Import Audio or Files
                        ImportAudioOrFilesCard { message in
                            dismiss()
                            store.showToast(message)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Plan a Meeting")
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

    private var membersSummary: String {
        let firstNames = members.prefix(2).compactMap { $0.split(separator: " ").first.map(String.init) }
        if members.count > 2 {
            return "\(firstNames.joined(separator: ", ")) +\(members.count - 2)"
        }
        return firstNames.joined(separator: ", ")
    }

    private func dateKey(for date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return MeetreeStore.keyOf(year: comps.year ?? 2026, month: comps.month ?? 12, day: comps.day ?? 1)
    }

    private func syncMembersForThread(_ threadId: String) {
        if threadId.isEmpty {
            members = [store.profile.name, "Priya Nair"]
            return
        }
        let groupParticipants = store.meetings
            .filter { $0.threadId == threadId }
            .flatMap(\.participants)
        var unique: [String] = []
        for p in groupParticipants where !unique.contains(p) {
            unique.append(p)
        }
        members = unique.isEmpty ? [store.profile.name, "Priya Nair"] : unique
    }
}

private struct ImportAudioOrFilesCard: View {
    let onSelect: (String) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "tray.and.arrow.down.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(EaseTokens.ink)
                .frame(width: 30, height: 30)
                .background(EaseTokens.surfaceMuted)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            Text("Import Audio or Files")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(EaseTokens.ink)

            Spacer()

            Menu {
                Button {
                    onSelect("Importing audio recording…")
                } label: {
                    Label("Audio File (.m4a, .mp3, .wav)", systemImage: "waveform")
                }

                Button {
                    onSelect("Opening Apple Voice Memos…")
                } label: {
                    Label("Apple Voice Memos", systemImage: "mic.square")
                }

                Button {
                    onSelect("Importing transcript or PDF…")
                } label: {
                    Label("Transcript or PDF", systemImage: "doc.text")
                }
            } label: {
                HStack(spacing: 4) {
                    Text("Choose")
                        .font(.subheadline.weight(.medium))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2.weight(.semibold))
                }
                .foregroundStyle(EaseTokens.inkSecondary)
            }
            .transaction { $0.animation = nil }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .easeCard(cornerRadius: 22)
    }
}

private struct DraftParticipantField: Identifiable {
    let id = UUID()
    var name: String = ""
    var contactValue: String = ""
}

struct ContactsPickerView: View {
    @Environment(MeetreeStore.self) private var store
    @Binding var selectedMembers: [String]
    @Environment(\.dismiss) private var dismiss

    @State private var draftParticipants: [DraftParticipantField] = []
    @State private var pendingDeleteId: UUID? = nil

    private let avatarColors: [Color] = [
        EaseTokens.coral,
        EaseTokens.lilacDeep,
        EaseTokens.green,
        EaseTokens.amber,
        EaseTokens.coralDeep,
        EaseTokens.ink
    ]

    var body: some View {
        List {
            Section("All Participants") {
                ForEach(Array(store.contacts.enumerated()), id: \.element.id) { index, contact in
                    let isSelected = selectedMembers.contains(contact.name)
                    Button {
                        withAnimation(EaseTokens.springAnimation) {
                            if isSelected {
                                if selectedMembers.count > 1 {
                                    selectedMembers.removeAll { $0 == contact.name }
                                }
                            } else {
                                selectedMembers.append(contact.name)
                            }
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(initials(for: contact.name))
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 38, height: 38)
                                .background(avatarColors[index % avatarColors.count])
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(contact.name)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(EaseTokens.ink)
                                if !contact.email.isEmpty {
                                    Text(contact.email)
                                        .font(.caption)
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }
                                if !contact.phone.isEmpty {
                                    Text(contact.phone)
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(EaseTokens.inkTertiary)
                                }
                            }

                            Spacer()

                            if isSelected {
                                Image(systemName: "checkmark")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(EaseTokens.coralDeep)
                            }
                        }
                        .padding(.vertical, 3)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .opacity
                    ))
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            withAnimation(EaseTokens.springAnimation) {
                                selectedMembers.removeAll { $0 == contact.name }
                                store.deleteContact(id: contact.id)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }

            Section {
                ForEach(Array($draftParticipants.enumerated()), id: \.element.id) { index, $entry in
                    let isDeleteShown = pendingDeleteId == entry.id

                    HStack(spacing: 10) {
                        if !isDeleteShown {
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    pendingDeleteId = entry.id
                                }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.plain)
                            .transition(.scale.combined(with: .opacity))
                        }

                        TextField("Participant \(index + 1)", text: $entry.name)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.blue)
                            .textContentType(.name)
                            .frame(minWidth: 96, maxWidth: 120, alignment: .leading)
                            .onTapGesture {
                                if isDeleteShown {
                                    withAnimation(EaseTokens.springAnimation) {
                                        pendingDeleteId = nil
                                    }
                                }
                            }

                        Divider()
                            .frame(height: 22)

                        TextField("Phone or email", text: $entry.contactValue)
                            .font(.subheadline)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onTapGesture {
                                if isDeleteShown {
                                    withAnimation(EaseTokens.springAnimation) {
                                        pendingDeleteId = nil
                                    }
                                }
                            }

                        if isDeleteShown {
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    draftParticipants.removeAll { $0.id == entry.id }
                                    pendingDeleteId = nil
                                }
                            } label: {
                                Text("Delete")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.red)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .transition(.move(edge: .trailing).combined(with: .opacity))
                        }
                    }
                    .padding(.vertical, 2)
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .move(edge: .top).combined(with: .opacity)
                    ))
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            withAnimation(EaseTokens.springAnimation) {
                                draftParticipants.removeAll { $0.id == entry.id }
                                if pendingDeleteId == entry.id {
                                    pendingDeleteId = nil
                                }
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }

                Button {
                    withAnimation(EaseTokens.springAnimation) {
                        pendingDeleteId = nil
                        draftParticipants.append(DraftParticipantField())
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.green)
                        Text("Add Participant")
                            .font(.body)
                            .foregroundStyle(EaseTokens.ink)
                    }
                    .padding(.vertical, 2)
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(EaseTokens.bg)
        .navigationTitle("Participants")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    if !draftParticipants.isEmpty {
                        commitDraftParticipants()
                    } else {
                        dismiss()
                    }
                }
                .fontWeight(.semibold)
                .foregroundStyle(EaseTokens.coralDeep)
            }
        }
    }

    private func commitDraftParticipants() {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
            for entry in draftParticipants {
                let rawName = entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
                let rawContact = entry.contactValue.trimmingCharacters(in: .whitespacesAndNewlines)
                let finalName = !rawName.isEmpty ? rawName : rawContact
                guard !finalName.isEmpty else { continue }
                let isEmail = rawContact.contains("@")
                store.addContact(
                    name: finalName,
                    phone: isEmail ? "" : rawContact,
                    email: isEmail ? rawContact : ""
                )
                if !selectedMembers.contains(finalName) {
                    selectedMembers.append(finalName)
                }
            }
            draftParticipants.removeAll()
            pendingDeleteId = nil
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

private struct NativeActionRow: View {
    let icon: String
    let iconBg: Color
    let iconColor: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 34, height: 34)
                .background(iconBg)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(EaseTokens.ink)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(EaseTokens.inkSecondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(EaseTokens.inkTertiary)
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }
}

struct ImportMediaSheetView: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NewMeetingSheetView()
    }
}

struct AllActionItemsSheetView: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private var assignedToMeEntries: [MeetreeStore.ActionItemEntry] {
        store.meetings.flatMap { m in
            m.actionItems
                .filter { $0.owner == store.profile.name }
                .map { MeetreeStore.ActionItemEntry(item: $0, meetingId: m.id, meetingTitle: m.title) }
        }
    }

    private var assignedByMeEntries: [MeetreeStore.ActionItemEntry] {
        store.meetings.flatMap { m in
            m.actionItems
                .filter { $0.owner != store.profile.name }
                .map { MeetreeStore.ActionItemEntry(item: $0, meetingId: m.id, meetingTitle: m.title) }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        if assignedToMeEntries.isEmpty && assignedByMeEntries.isEmpty {
                            Text("All caught up.")
                                .font(.subheadline)
                                .foregroundStyle(EaseTokens.inkSecondary)
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .easeCard()
                        } else {
                            if !assignedToMeEntries.isEmpty {
                                SectionHeaderRow(title: "Assigned to me")
                                VStack(spacing: 10) {
                                    ForEach(assignedToMeEntries) { entry in
                                        ActionItemCardView(
                                            entry: entry,
                                            isAssignedToMe: true,
                                            onToggleDone: {
                                                withAnimation(EaseTokens.springAnimation) {
                                                    store.toggleActionItem(id: entry.item.id)
                                                }
                                            },
                                            onNudge: {
                                                store.nudgeOwner(entry.item.owner)
                                            },
                                            onViewDetails: {
                                                dismiss()
                                                store.push(.taskDetail(meetingId: entry.meetingId, actionId: entry.item.id))
                                            }
                                        )
                                    }
                                }
                            }

                            if !assignedByMeEntries.isEmpty {
                                SectionHeaderRow(title: "Assigned by me")
                                VStack(spacing: 10) {
                                    ForEach(assignedByMeEntries) { entry in
                                        ActionItemCardView(
                                            entry: entry,
                                            isAssignedToMe: false,
                                            onToggleDone: {
                                                withAnimation(EaseTokens.springAnimation) {
                                                    store.toggleActionItem(id: entry.item.id)
                                                }
                                            },
                                            onNudge: {
                                                store.nudgeOwner(entry.item.owner)
                                            },
                                            onViewDetails: {
                                                dismiss()
                                                store.push(.taskDetail(meetingId: entry.meetingId, actionId: entry.item.id))
                                            }
                                        )
                                    }
                                }
                            }
                        }

                        Button {
                            dismiss()
                            store.push(.actionItems(meetingId: nil))
                        } label: {
                            Label("Open Full Action Items", systemImage: "checklist")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(EaseTokens.ink)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("All Action Items")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    EaseChip(text: "\(store.openActionItems.count) open", style: .coral)
                }
            }
        }
    }
}

struct QuickScheduleSheetView: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var reschedulingMeeting: ScheduledMeeting? = nil
    var embeddedInNavigationStack: Bool = false
    var onSaved: (() -> Void)? = nil

    @State private var title: String = ""
    @State private var agenda: String = ""
    @State private var venue: String = ""
    @State private var meetingDate: Date = Date()
    @State private var durationMinutes: Int = 60
    @State private var selectedThreadId: String = ""
    @State private var selectedDomain: String = "General"
    @State private var members: [String] = ["Aarav Sharma", "Priya Nair"]
    @State private var didLoadInitial = false

    private var isRescheduling: Bool {
        reschedulingMeeting != nil
    }

    private var selectedThreadName: String {
        store.threads.first { $0.id == selectedThreadId }?.name ?? "None"
    }

    var body: some View {
        if embeddedInNavigationStack {
            contentBody
        } else {
            NavigationStack {
                contentBody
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

    private var contentBody: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                        TextField("Meeting title", text: $title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(EaseTokens.ink)
                            .padding(.horizontal, 4)
                            .padding(.top, 4)

                        // Card 1: Agenda, Date & Time, Venue
                        VStack(spacing: 0) {
                            AgendaInputRow(agenda: $agenda)

                            Divider().padding(.leading, 54)

                            DateTimePickerRow(meetingDate: $meetingDate)

                            Divider().padding(.leading, 54)

                            VenuePickerRow(venue: $venue)
                        }
                        .easeCard(cornerRadius: 22)

                        // Card 2: Link to, Domain & Participants (Participants layout unchanged)
                        VStack(spacing: 0) {
                            HStack(spacing: 12) {
                                Image(systemName: "folder.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(EaseTokens.green)
                                    .frame(width: 28, height: 28)
                                    .background(EaseTokens.greenSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                Text("Link to")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(EaseTokens.ink)

                                Spacer()

                                Menu {
                                    Button {
                                        selectedThreadId = ""
                                    } label: {
                                        if selectedThreadId.isEmpty {
                                            Label("None", systemImage: "checkmark")
                                        } else {
                                            Text("None")
                                        }
                                    }

                                    ForEach(store.threads) { thread in
                                        Button {
                                            selectedThreadId = thread.id
                                        } label: {
                                            if selectedThreadId == thread.id {
                                                Label(thread.name, systemImage: "checkmark")
                                            } else {
                                                Text(thread.name)
                                            }
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(selectedThreadName)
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

                            DomainPickerRow(selectedDomain: $selectedDomain)

                            Divider().padding(.leading, 54)

                            NavigationLink {
                                ContactsPickerView(selectedMembers: $members)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(EaseTokens.lilacDeep)
                                        .frame(width: 28, height: 28)
                                        .background(EaseTokens.lilacSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                    AvatarStack(participants: members, borderColor: EaseTokens.surface)

                                    Text(membersSummary)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                        .lineLimit(1)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkTertiary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .easeCard(cornerRadius: 22)

                        // Primary CTA: Plan a Meeting / Reschedule Meeting
                        Button {
                            let key = dateKey(for: meetingDate)
                            let timeStr = meetingDate.formatted(.dateTime.hour().minute())
                            let threadVal = selectedThreadId.isEmpty ? nil : selectedThreadId

                            if let existing = reschedulingMeeting {
                                store.rescheduleMeeting(
                                    id: existing.id,
                                    title: title,
                                    agenda: agenda,
                                    venue: venue,
                                    domain: selectedDomain,
                                    dateKey: key,
                                    time: timeStr,
                                    durationMinutes: durationMinutes,
                                    threadId: threadVal,
                                    participants: members
                                )
                            } else {
                                store.addScheduledMeeting(
                                    title: title,
                                    agenda: agenda,
                                    venue: venue,
                                    domain: selectedDomain,
                                    dateKey: key,
                                    time: timeStr,
                                    durationMinutes: durationMinutes,
                                    threadId: threadVal,
                                    participants: members
                                )
                            }
                            store.selectedDateKey = key
                            if let onSaved {
                                onSaved()
                            } else {
                                dismiss()
                            }
                        } label: {
                            Label(
                                isRescheduling ? "Reschedule Meeting" : "Plan a Meeting",
                                systemImage: "calendar.badge.plus"
                            )
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(EaseTokens.coralBentoGradient)
                            .clipShape(Capsule())
                            .shadow(color: Color(hex: 0xFF622B, alpha: 0.24), radius: 10, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)

                        let dayMeetings = store.scheduled.filter { $0.dateKey == store.selectedDateKey }
                        if !isRescheduling && !dayMeetings.isEmpty {
                            // OR Divider
                            HStack(spacing: 12) {
                                Rectangle()
                                    .fill(EaseTokens.border)
                                    .frame(height: 1)
                                Text("OR")
                                    .font(.caption2.weight(.bold))
                                    .tracking(1.2)
                                    .foregroundStyle(EaseTokens.inkTertiary)
                                Rectangle()
                                    .fill(EaseTokens.border)
                                    .frame(height: 1)
                            }

                            // Single Reschedule Meeting Row -> opens merged Reschedule screen directly
                            NavigationLink {
                                RescheduleMergedView(
                                    dateKey: store.selectedDateKey,
                                    onSaved: { dismiss() }
                                )
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "calendar.badge.clock")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(EaseTokens.lilacDeep)
                                        .frame(width: 32, height: 32)
                                        .background(EaseTokens.lilacSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                                    Text("Reschedule Meeting")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(EaseTokens.ink)

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkTertiary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .easeCard(cornerRadius: 22)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
            }
        }
        .navigationTitle(isRescheduling ? "Reschedule Meeting" : "Plan a Meeting")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !didLoadInitial, let existing = reschedulingMeeting {
                didLoadInitial = true
                title = existing.title
                agenda = existing.agenda
                venue = existing.venue
                durationMinutes = existing.durationMinutes
                selectedThreadId = existing.threadId ?? ""
                selectedDomain = existing.domain
                members = existing.participants.isEmpty ? [store.profile.name] : existing.participants
            }
        }
    }

    private var membersSummary: String {
        let firstNames = members.prefix(2).compactMap { $0.split(separator: " ").first.map(String.init) }
        if members.count > 2 {
            return "\(firstNames.joined(separator: ", ")) +\(members.count - 2)"
        }
        return firstNames.joined(separator: ", ")
    }

    private func dateKey(for date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return MeetreeStore.keyOf(year: comps.year ?? 2026, month: comps.month ?? 12, day: comps.day ?? 1)
    }
}

private struct RescheduleMergedView: View {
    @Environment(MeetreeStore.self) private var store
    let dateKey: String
    let onSaved: () -> Void

    @State private var selectedMeetingId: String = ""
    @State private var agenda: String = ""
    @State private var venue: String = ""
    @State private var meetingDate: Date = Date()
    @State private var selectedThreadId: String = ""
    @State private var selectedDomain: String = "General"
    @State private var members: [String] = ["Aarav Sharma", "Priya Nair"]
    @State private var didInit = false

    private var dayMeetings: [ScheduledMeeting] {
        store.scheduled.filter { $0.dateKey == dateKey }
    }

    private var selectedMeeting: ScheduledMeeting? {
        dayMeetings.first { $0.id == selectedMeetingId } ?? dayMeetings.first
    }

    private var selectedThreadName: String {
        store.threads.first { $0.id == selectedThreadId }?.name ?? "None"
    }

    private var membersSummary: String {
        let firstNames = members.prefix(2).compactMap { $0.split(separator: " ").first.map(String.init) }
        if members.count > 2 {
            return "\(firstNames.joined(separator: ", ")) +\(members.count - 2)"
        }
        return firstNames.joined(separator: ", ")
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    // Meeting Selector + Date & Time
                    VStack(spacing: 0) {
                        HStack(spacing: 12) {
                            Image(systemName: "calendar.badge.clock")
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
                                ForEach(dayMeetings) { item in
                                    Button {
                                        loadMeeting(item)
                                    } label: {
                                        if selectedMeeting?.id == item.id {
                                            Label("\(item.title) (\(item.time))", systemImage: "checkmark")
                                        } else {
                                            Text("\(item.title) (\(item.time))")
                                        }
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(selectedMeeting?.title ?? "Select meeting")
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
                            Image(systemName: "calendar")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(EaseTokens.coralDeep)
                                .frame(width: 28, height: 28)
                                .background(EaseTokens.coralSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                            DatePicker("Date", selection: $meetingDate, displayedComponents: .date)
                                .font(.subheadline.weight(.medium))
                                .tint(EaseTokens.coralDeep)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)

                        Divider().padding(.leading, 54)

                        HStack(spacing: 12) {
                            Image(systemName: "clock")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(EaseTokens.amber)
                                .frame(width: 28, height: 28)
                                .background(EaseTokens.amberSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                            DatePicker("Time", selection: $meetingDate, displayedComponents: .hourAndMinute)
                                .font(.subheadline.weight(.medium))
                                .tint(EaseTokens.coralDeep)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }
                    .easeCard(cornerRadius: 22)

                    // Venue, Link to, Domain & Participants
                    VStack(spacing: 0) {
                        VenuePickerRow(venue: $venue)

                        Divider().padding(.leading, 54)

                        HStack(spacing: 12) {
                            Image(systemName: "folder.fill")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(EaseTokens.green)
                                .frame(width: 28, height: 28)
                                .background(EaseTokens.greenSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                            Text("Link to")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(EaseTokens.ink)

                            Spacer()

                            Menu {
                                Button {
                                    selectedThreadId = ""
                                } label: {
                                    if selectedThreadId.isEmpty {
                                        Label("None", systemImage: "checkmark")
                                    } else {
                                        Text("None")
                                    }
                                }

                                ForEach(store.threads) { thread in
                                    Button {
                                        selectedThreadId = thread.id
                                    } label: {
                                        if selectedThreadId == thread.id {
                                            Label(thread.name, systemImage: "checkmark")
                                        } else {
                                            Text(thread.name)
                                        }
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(selectedThreadName)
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

                        DomainPickerRow(selectedDomain: $selectedDomain)

                        Divider().padding(.leading, 54)

                        NavigationLink {
                            ContactsPickerView(selectedMembers: $members)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "person.2.fill")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(EaseTokens.lilacDeep)
                                    .frame(width: 28, height: 28)
                                    .background(EaseTokens.lilacSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                AvatarStack(participants: members, borderColor: EaseTokens.surface)

                                Text(membersSummary)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .lineLimit(1)

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkTertiary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .easeCard(cornerRadius: 22)

                    // Agenda Input Card
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Agenda")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(EaseTokens.inkSecondary)
                            .textCase(.uppercase)
                            .tracking(0.5)
                        TextField("Add agenda (topics, goals…)", text: $agenda, axis: .vertical)
                            .font(.subheadline)
                            .foregroundStyle(EaseTokens.ink)
                            .lineLimit(2...4)
                    }
                    .padding(14)
                    .easeCard(cornerRadius: 22)

                    Button {
                        guard let target = selectedMeeting else { return }
                        let key = keyForDate(meetingDate)
                        let timeStr = meetingDate.formatted(.dateTime.hour().minute())
                        let threadVal = selectedThreadId.isEmpty ? nil : selectedThreadId
                        store.rescheduleMeeting(
                            id: target.id,
                            title: target.title,
                            agenda: agenda,
                            venue: venue,
                            domain: selectedDomain,
                            dateKey: key,
                            time: timeStr,
                            durationMinutes: target.durationMinutes,
                            threadId: threadVal,
                            participants: members
                        )
                        store.selectedDateKey = key
                        onSaved()
                    } label: {
                        Label("Reschedule Meeting", systemImage: "calendar.badge.clock")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(EaseTokens.coralBentoGradient)
                            .clipShape(Capsule())
                            .shadow(color: Color(hex: 0xFF622B, alpha: 0.24), radius: 10, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Reschedule Meeting")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if !didInit, let first = dayMeetings.first {
                didInit = true
                loadMeeting(first)
            }
        }
    }

    private func loadMeeting(_ item: ScheduledMeeting) {
        selectedMeetingId = item.id
        agenda = item.agenda
        venue = item.venue
        selectedThreadId = item.threadId ?? ""
        selectedDomain = item.domain
        members = item.participants.isEmpty ? [store.profile.name] : item.participants
    }

    private func keyForDate(_ date: Date) -> String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return MeetreeStore.keyOf(year: comps.year ?? 2026, month: comps.month ?? 12, day: comps.day ?? 1)
    }
}

private struct AgendaInputRow: View {
    @Binding var agenda: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "list.bullet.rectangle.portrait.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(EaseTokens.coralDeep)
                .frame(width: 28, height: 28)
                .background(EaseTokens.coralSoft)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .padding(.top, 2)

            TextField("What do you plan to cover? (optional)", text: $agenda, axis: .vertical)
                .font(.subheadline)
                .foregroundStyle(EaseTokens.ink)
                .lineLimit(1...4)
                .padding(.top, 4)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
    }
}

private struct DateTimePickerRow: View {
    @Binding var meetingDate: Date

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "calendar")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(EaseTokens.coralDeep)
                .frame(width: 28, height: 28)
                .background(EaseTokens.coralSoft)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

            Text("When")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(EaseTokens.ink)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

            Spacer(minLength: 4)

            DatePicker(
                "When",
                selection: $meetingDate,
                displayedComponents: [.date, .hourAndMinute]
            )
            .labelsHidden()
            .fixedSize(horizontal: true, vertical: false)
            .tint(EaseTokens.coralDeep)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
    }
}

private struct VenuePickerRow: View {
    @Binding var venue: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(EaseTokens.amber)
                .frame(width: 28, height: 28)
                .background(EaseTokens.amberSoft)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

            Text("Venue")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(EaseTokens.ink)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)

            TextField("Location or room (optional)", text: $venue)
                .font(.subheadline)
                .foregroundStyle(EaseTokens.ink)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

private struct DomainPickerRow: View {
    @Binding var selectedDomain: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "tag.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(EaseTokens.coralDeep)
                .frame(width: 28, height: 28)
                .background(EaseTokens.coralSoft)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

            Text("Domain")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(EaseTokens.ink)

            Spacer()

            Menu {
                ForEach(MeetreeStore.domains, id: \.self) { domain in
                    Button {
                        selectedDomain = domain
                    } label: {
                        if selectedDomain == domain {
                            Label(domain, systemImage: "checkmark")
                        } else {
                            Text(domain)
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selectedDomain)
                        .font(.subheadline.weight(.medium))
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2.weight(.semibold))
                }
                .foregroundStyle(EaseTokens.inkSecondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

struct ScheduledMeetingDetailSheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let meeting: ScheduledMeeting

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        // Editorial Title (matching Plan a Meeting sheet)
                        Text(meeting.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(EaseTokens.ink)
                            .padding(.horizontal, 4)
                            .padding(.top, 4)

                        // Colorful Details Card
                        VStack(spacing: 0) {
                            detailRow(
                                icon: "person.crop.circle.fill",
                                iconBg: EaseTokens.coralSoft,
                                iconColor: EaseTokens.coralDeep,
                                label: "Scheduled by",
                                value: meeting.organizer
                            )

                            Divider().padding(.leading, 54)

                            detailRow(
                                icon: "clock.fill",
                                iconBg: EaseTokens.amberSoft,
                                iconColor: EaseTokens.amber,
                                label: "Time",
                                value: meeting.time
                            )

                            Divider().padding(.leading, 54)

                            detailRow(
                                icon: "timer",
                                iconBg: EaseTokens.lilacSoft,
                                iconColor: EaseTokens.lilacDeep,
                                label: "Duration",
                                value: "\(meeting.durationMinutes) min"
                            )

                            Divider().padding(.leading, 54)

                            detailRow(
                                icon: "tag.fill",
                                iconBg: EaseTokens.coralSoft,
                                iconColor: EaseTokens.coralDeep,
                                label: "Domain",
                                value: meeting.domain
                            )

                            if !meeting.venue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                Divider().padding(.leading, 54)

                                detailRow(
                                    icon: "mappin.and.ellipse",
                                    iconBg: EaseTokens.amberSoft,
                                    iconColor: EaseTokens.amber,
                                    label: "Venue",
                                    value: meeting.venue
                                )
                            }

                            if !meeting.participants.isEmpty {
                                Divider().padding(.leading, 54)

                                HStack(spacing: 12) {
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(EaseTokens.green)
                                        .frame(width: 28, height: 28)
                                        .background(EaseTokens.greenSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                    Text("Participants")
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(EaseTokens.ink)

                                    Spacer()

                                    AvatarStack(participants: meeting.participants, borderColor: EaseTokens.surface)

                                    Text("\(meeting.participants.count)")
                                        .font(.subheadline.weight(.semibold).monospacedDigit())
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                            }
                        }
                        .easeCard(cornerRadius: 22)

                        if !meeting.agenda.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Agenda")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .textCase(.uppercase)
                                    .tracking(0.5)
                                Text(meeting.agenda)
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .easeCard(cornerRadius: 22)
                        }

                        // Primary CTA: Start Meeting Now (matching Plan a Meeting sheet)
                        Button {
                            dismiss()
                            store.startScheduled(meeting.id)
                        } label: {
                            Label("Start Meeting Now", systemImage: "mic.fill")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(EaseTokens.coralBentoGradient)
                                .clipShape(Capsule())
                                .shadow(color: Color(hex: 0xFF622B, alpha: 0.24), radius: 10, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)

                        // OR Divider
                        HStack(spacing: 12) {
                            Rectangle()
                                .fill(EaseTokens.border)
                                .frame(height: 1)
                            Text("OR")
                                .font(.caption2.weight(.bold))
                                .tracking(1.2)
                                .foregroundStyle(EaseTokens.inkTertiary)
                            Rectangle()
                                .fill(EaseTokens.border)
                                .frame(height: 1)
                        }

                        // Reschedule Meeting Row (pushes natively inside same NavigationStack)
                        NavigationLink {
                            QuickScheduleSheetView(
                                reschedulingMeeting: meeting,
                                embeddedInNavigationStack: true,
                                onSaved: { dismiss() }
                            )
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "calendar.badge.clock")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(EaseTokens.lilacDeep)
                                    .frame(width: 32, height: 32)
                                    .background(EaseTokens.lilacSoft)
                                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                                Text("Reschedule Meeting")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(EaseTokens.ink)

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkTertiary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .easeCard(cornerRadius: 22)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Scheduled Meeting")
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

    private func detailRow(icon: String, iconBg: Color, iconColor: Color, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 28, height: 28)
                .background(iconBg)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(EaseTokens.ink)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(EaseTokens.inkSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

#Preview("Plan a Meeting Sheet") {
    NewMeetingSheetView()
        .environment(MeetreeStore())
}

#Preview("All Action Items Sheet") {
    AllActionItemsSheetView()
        .environment(MeetreeStore())
}

#Preview("Quick Schedule Sheet") {
    QuickScheduleSheetView()
        .environment(MeetreeStore())
}
