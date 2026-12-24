import SwiftUI
import UIKit

struct MinutesScreen: View {
    @Environment(MeetreeStore.self) private var store
    let meetingId: String

    @State private var isPlaying = false
    @State private var playbackProgress: Double = 0.28
    @State private var playbackSpeed = "1.0×"
    @State private var selectedTab: MinutesTab = .summary
    @State private var activeTranscriptLineId: String? = nil
    @State private var showShareSheet = false
    @State private var showAllParticipants = false
    @State private var showLabelSpeakersSheet = false
    @State private var pendingLabelAfterAdd = false
    @State private var showRenameAlert = false
    @State private var draftMeetingTitle = ""
    @State private var copiedSummary = false
    @State private var editingSpeakerLine: TranscriptLine? = nil
    @State private var customSpeakerName = ""

    private enum MinutesTab: String, CaseIterable {
        case summary = "Summary"
        case transcript = "Transcript"
    }

    private var meeting: Meeting? {
        store.meeting(for: meetingId)
    }

    var body: some View {
        ZStack {
            AmbientCanvas()

            if let m = meeting {
                let thread = store.thread(for: m.threadId)
                let threadIdx = thread.flatMap { t in store.threads.firstIndex(where: { $0.id == t.id }) } ?? 0
                let isCoralThread = threadIdx.isMultiple(of: 2)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Clean Organized Header: Title first, structured tag row, aligned icon metadata strip
                        VStack(alignment: .leading, spacing: 10) {
                            Text(m.title)
                                .font(.title2.weight(.heavy))
                                .tracking(-0.6)
                                .foregroundStyle(EaseTokens.ink)
                                .fixedSize(horizontal: false, vertical: true)

                            if thread != nil || (!m.domain.isEmpty && m.domain != "General") {
                                HStack(spacing: 8) {
                                    if let thread {
                                        Text(thread.name)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(isCoralThread ? EaseTokens.coralDeep : EaseTokens.lilacDeep)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(isCoralThread ? EaseTokens.coralSoft : EaseTokens.lilacSoft)
                                            .clipShape(Capsule())
                                    }

                                    if !m.domain.isEmpty && m.domain != "General" {
                                        Text(m.domain)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 4)
                                            .background(EaseTokens.surfaceMuted)
                                            .clipShape(Capsule())
                                    }
                                }
                            }

                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 14) {
                                    Label(m.date, systemImage: "calendar")
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(EaseTokens.inkSecondary)

                                    Label(m.duration, systemImage: "clock")
                                        .font(.caption.weight(.medium).monospacedDigit())
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }

                                if !m.venue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    Label(m.venue, systemImage: "mappin.and.ellipse")
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }
                            }
                        }
                        .padding(.bottom, 18)

                        // Native Participants Row (opens sheet; shows "+ Add Participant" when empty for Instant Record)
                        Button {
                            if m.participants.isEmpty && !m.speakersLabeled {
                                pendingLabelAfterAdd = true
                            }
                            showAllParticipants = true
                        } label: {
                            HStack(spacing: 12) {
                                if m.participants.isEmpty {
                                    HStack(spacing: -8) {
                                        ForEach(0..<2, id: \.self) { idx in
                                            Image(systemName: "person.fill")
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundStyle(EaseTokens.inkSecondary)
                                                .frame(width: 30, height: 30)
                                                .background(EaseTokens.surfaceMuted)
                                                .clipShape(Circle())
                                                .overlay(
                                                    Circle()
                                                        .stroke(EaseTokens.surface, lineWidth: 2)
                                                )
                                                .zIndex(Double(10 - idx))
                                        }
                                    }

                                    Label("Add Participant", systemImage: "plus")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(EaseTokens.coralDeep)
                                } else {
                                    HStack(spacing: -8) {
                                        ForEach(Array(m.participants.prefix(4).enumerated()), id: \.offset) { idx, name in
                                            Text(participantInitials(for: name))
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundStyle(.white)
                                                .frame(width: 30, height: 30)
                                                .background(speakerColor(index: idx))
                                                .clipShape(Circle())
                                                .overlay(
                                                    Circle()
                                                        .stroke(EaseTokens.surface, lineWidth: 2)
                                                )
                                                .zIndex(Double(10 - idx))
                                        }
                                    }

                                    Text("\(m.participants.count) Participants")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(EaseTokens.ink)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary.opacity(0.6))
                            }
                            .padding(.horizontal, 15)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .easeCard(cornerRadius: 18)
                        .padding(.bottom, !m.speakersLabeled && !m.participants.isEmpty ? 12 : 18)

                        // Prominent First-Time Flow Banner: Label Speakers (only once participants exist)
                        if !m.participants.isEmpty && !m.speakersLabeled {
                            Button {
                                showLabelSpeakersSheet = true
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "waveform.and.person.filled")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 36, height: 36)
                                        .background(EaseTokens.lilacDeep)
                                        .clipShape(Circle())

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Label Speakers")
                                            .font(.subheadline.weight(.bold))
                                            .foregroundStyle(EaseTokens.ink)
                                        Text("Match detected voices to \(m.participants.count) participants.")
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                            .lineLimit(2)
                                    }

                                    Spacer()

                                    Text("Label")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(EaseTokens.ink)
                                        .clipShape(Capsule())
                                }
                                .padding(14)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .background(Color(hex: 0xF8F2FF))
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(EaseTokens.lilacDeep.opacity(0.28), lineWidth: 1)
                            )
                            .padding(.bottom, 18)
                        }

                        // Summary / Transcript Segmented Control
                        Picker("Minutes View", selection: $selectedTab.animation(EaseTokens.springAnimation)) {
                            ForEach(MinutesTab.allCases, id: \.self) { tab in
                                Text(tab.rawValue).tag(tab)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.bottom, 18)

                        if selectedTab == .summary {
                            // Agenda Points Card (always shown before Summary)
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Image(systemName: "list.bullet.rectangle.portrait.fill")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(EaseTokens.coralDeep)
                                        .frame(width: 24, height: 24)
                                        .background(EaseTokens.coralSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                                    Text("Agenda")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(EaseTokens.ink)

                                    Spacer()

                                    if !m.agendaPoints.isEmpty {
                                        Text("\(m.agendaPoints.count) \(m.agendaPoints.count == 1 ? "point" : "points")")
                                            .font(.caption2.weight(.semibold).monospacedDigit())
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }
                                }

                                if m.agendaPoints.isEmpty {
                                    Text("No preset agenda for this session.")
                                        .font(.subheadline)
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                } else {
                                    VStack(alignment: .leading, spacing: 7) {
                                        ForEach(Array(m.agendaPoints.enumerated()), id: \.offset) { _, point in
                                            HStack(alignment: .top, spacing: 9) {
                                                Circle()
                                                    .fill(EaseTokens.coral)
                                                    .frame(width: 6, height: 6)
                                                    .padding(.top, 6)

                                                Text(point)
                                                    .font(.subheadline)
                                                    .foregroundStyle(EaseTokens.ink)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .easeCard(cornerRadius: 20)
                            .padding(.bottom, 12)

                            // Clean Summary Card (no AI sparkles, no quote/Arnab)
                            VStack(alignment: .leading, spacing: 14) {
                                HStack(spacing: 8) {
                                    Text("Summary")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(EaseTokens.ink)

                                    Spacer()

                                    Button {
                                        UIPasteboard.general.string = m.summary
                                        withAnimation(EaseTokens.springAnimation) {
                                            copiedSummary = true
                                        }
                                        store.showToast("Summary copied")
                                        Task {
                                            try? await Task.sleep(for: .seconds(1.8))
                                            withAnimation(EaseTokens.springAnimation) {
                                                copiedSummary = false
                                            }
                                        }
                                    } label: {
                                        Label(
                                            copiedSummary ? "Copied" : "Copy",
                                            systemImage: copiedSummary ? "checkmark" : "doc.on.doc"
                                        )
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(copiedSummary ? EaseTokens.green : EaseTokens.inkSecondary)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(EaseTokens.surfaceMuted)
                                        .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }

                                Text(m.summary)
                                    .font(.subheadline)
                                    .lineSpacing(4.5)
                                    .foregroundStyle(EaseTokens.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: 0xFFF7F4), Color(hex: 0xFFFFFF)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .strokeBorder(EaseTokens.coral.opacity(0.14), lineWidth: 1)
                            )
                            .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
                            .padding(.bottom, 20)

                            // Main Action Items Preview directly after Summary (Progressive Disclosure -> ActionItemsScreen)
                            let mainActions = Array(
                                m.actionItems
                                    .sorted { lhs, rhs in
                                        if lhs.done != rhs.done { return !lhs.done }
                                        if lhs.important != rhs.important { return lhs.important }
                                        return false
                                    }
                                    .prefix(3)
                            )
                            let openActionsCount = m.actionItems.filter { !$0.done }.count

                            Button {
                                store.push(.actionItems(meetingId: m.id))
                            } label: {
                                VStack(alignment: .leading, spacing: 0) {
                                    HStack(spacing: 10) {
                                        Image(systemName: "checklist")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(EaseTokens.lilacDeep)
                                            .frame(width: 26, height: 26)
                                            .background(EaseTokens.lilacSoft)
                                            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))

                                        Text("Action Items")
                                            .font(.subheadline.weight(.bold))
                                            .foregroundStyle(EaseTokens.ink)

                                        Spacer()

                                        if !m.actionItems.isEmpty {
                                            Text(openActionsCount > 0 ? "\(openActionsCount) open" : "All done")
                                                .font(.caption2.weight(.bold).monospacedDigit())
                                                .foregroundStyle(openActionsCount > 0 ? EaseTokens.lilacDeep : EaseTokens.green)
                                                .padding(.horizontal, 9)
                                                .padding(.vertical, 4)
                                                .background(openActionsCount > 0 ? EaseTokens.lilacSoft : EaseTokens.greenSoft)
                                                .clipShape(Capsule())
                                        }

                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(EaseTokens.inkSecondary.opacity(0.65))
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)

                                    Divider().padding(.leading, 16)

                                    if mainActions.isEmpty {
                                        HStack {
                                            Text("No action items yet — tap to add")
                                                .font(.subheadline)
                                                .foregroundStyle(EaseTokens.inkSecondary)
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(EaseTokens.inkTertiary)
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 13)
                                    } else {
                                        VStack(spacing: 0) {
                                            ForEach(Array(mainActions.enumerated()), id: \.element.id) { idx, item in
                                                HStack(alignment: .top, spacing: 11) {
                                                    Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                                                        .font(.subheadline.weight(.semibold))
                                                        .foregroundStyle(item.done ? EaseTokens.green : (item.important ? EaseTokens.coralDeep : EaseTokens.lilacDeep))
                                                        .padding(.top, 1)

                                                    VStack(alignment: .leading, spacing: 3) {
                                                        Text(item.text)
                                                            .font(.subheadline.weight(.medium))
                                                            .foregroundStyle(item.done ? EaseTokens.inkSecondary : EaseTokens.ink)
                                                            .strikethrough(item.done)
                                                            .multilineTextAlignment(.leading)
                                                            .lineLimit(2)

                                                        HStack(spacing: 6) {
                                                            Text(item.owner == store.profile.name ? "Assigned to you · by \(item.assignedBy)" : "Assigned to \(item.owner)")
                                                                .font(.caption2.weight(.medium))
                                                                .foregroundStyle(EaseTokens.inkSecondary)

                                                            if item.important && !item.done {
                                                                Text("· Important")
                                                                    .font(.caption2.weight(.bold))
                                                                    .foregroundStyle(EaseTokens.coralDeep)
                                                            }
                                                        }
                                                    }

                                                    Spacer(minLength: 6)

                                                    Image(systemName: "chevron.right")
                                                        .font(.caption2.weight(.semibold))
                                                        .foregroundStyle(EaseTokens.inkTertiary)
                                                        .padding(.top, 4)
                                                }
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 12)

                                                if idx < mainActions.count - 1 {
                                                    Divider().padding(.leading, 44)
                                                }
                                            }
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .easeCard(cornerRadius: 20)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .padding(.bottom, 20)

                            if !m.decisions.isEmpty {
                                SectionHeaderRow(
                                    title: "Decisions",
                                    trailingText: "\(m.decisions.count)",
                                    trailingColor: EaseTokens.green
                                )

                                VStack(spacing: 0) {
                                    ForEach(Array(m.decisions.enumerated()), id: \.offset) { idx, decision in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(EaseTokens.green)
                                                .frame(width: 24, height: 24)
                                                .background(EaseTokens.greenSoft)
                                                .clipShape(Circle())
                                                .padding(.top, 1)

                                            Text(decision)
                                                .font(.subheadline.weight(.medium))
                                                .lineSpacing(3)
                                                .foregroundStyle(EaseTokens.ink)
                                                .fixedSize(horizontal: false, vertical: true)
                                            Spacer()
                                        }
                                        .padding(16)
                                        if idx < m.decisions.count - 1 {
                                            Divider().padding(.leading, 52)
                                        }
                                    }
                                }
                                .easeCard(cornerRadius: 20)
                                .padding(.bottom, 20)
                            }

                            let claimsList = m.claims.isEmpty ? [m.summary] : m.claims
                            if !claimsList.isEmpty {
                                SectionHeaderRow(
                                    title: "Claims",
                                    trailingText: "\(claimsList.count)",
                                    trailingColor: EaseTokens.lilacDeep
                                )

                                VStack(spacing: 0) {
                                    ForEach(Array(claimsList.enumerated()), id: \.offset) { idx, claim in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: "text.quote")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(EaseTokens.lilacDeep)
                                                .frame(width: 24, height: 24)
                                                .background(EaseTokens.lilacSoft)
                                                .clipShape(Circle())
                                                .padding(.top, 1)

                                            Text(claim)
                                                .font(.subheadline.weight(.medium))
                                                .lineSpacing(3)
                                                .foregroundStyle(EaseTokens.ink)
                                                .fixedSize(horizontal: false, vertical: true)
                                            Spacer()
                                        }
                                        .padding(16)
                                        if idx < claimsList.count - 1 {
                                            Divider().padding(.leading, 52)
                                        }
                                    }
                                }
                                .easeCard(cornerRadius: 20)
                                .padding(.bottom, 20)
                            }

                            let prereqsList = m.prerequisites.isEmpty ? [
                                "Staging API endpoints verified before QA sign-off",
                                "Design tokens synced with Figma library"
                            ] : m.prerequisites
                            SectionHeaderRow(
                                title: "Prerequisites",
                                trailingText: "\(prereqsList.count)",
                                trailingColor: EaseTokens.coralDeep
                            )

                            VStack(spacing: 0) {
                                ForEach(Array(prereqsList.enumerated()), id: \.offset) { idx, prereq in
                                    HStack(alignment: .top, spacing: 12) {
                                        Image(systemName: "list.bullet.clipboard")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundStyle(EaseTokens.coralDeep)
                                            .frame(width: 24, height: 24)
                                            .background(EaseTokens.coralSoft)
                                            .clipShape(Circle())
                                            .padding(.top, 1)

                                        Text(prereq)
                                            .font(.subheadline.weight(.medium))
                                            .lineSpacing(3)
                                            .foregroundStyle(EaseTokens.ink)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Spacer()
                                    }
                                    .padding(16)
                                    if idx < prereqsList.count - 1 {
                                        Divider().padding(.leading, 52)
                                    }
                                }
                            }
                            .easeCard(cornerRadius: 20)
                            .padding(.bottom, 20)

                            if !m.openQuestions.isEmpty {
                                SectionHeaderRow(
                                    title: "Open questions",
                                    trailingText: "\(m.openQuestions.count)",
                                    trailingColor: EaseTokens.coralDeep
                                )

                                VStack(spacing: 0) {
                                    ForEach(Array(m.openQuestions.enumerated()), id: \.offset) { idx, question in
                                        HStack(alignment: .top, spacing: 12) {
                                            Image(systemName: "questionmark")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(EaseTokens.coralDeep)
                                                .frame(width: 24, height: 24)
                                                .background(EaseTokens.coralSoft)
                                                .clipShape(Circle())
                                                .padding(.top, 1)

                                            Text(question)
                                                .font(.subheadline)
                                                .lineSpacing(3)
                                                .foregroundStyle(EaseTokens.ink)
                                                .fixedSize(horizontal: false, vertical: true)
                                            Spacer()
                                        }
                                        .padding(16)
                                        if idx < m.openQuestions.count - 1 {
                                            Divider().padding(.leading, 52)
                                        }
                                    }
                                }
                                .easeCard(cornerRadius: 20)
                                .padding(.bottom, 20)
                            }

                            // Clean full-width Done button at bottom (Summary tab only)
                            Button {
                                if !m.reviewed {
                                    store.markReviewed(meetingId: m.id)
                                }
                                store.popToMeetings()
                            } label: {
                                Text("Done")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(EaseTokens.ink)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 4)
                        } else {
                            // Full Recording Audio Player + Minute-by-Minute / Full Transcript
                            let totalSec = totalSeconds(for: m.duration)
                            let currentSec = Int(Double(totalSec) * playbackProgress)

                            VStack(spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Full Recording")
                                            .font(.subheadline.weight(.bold))
                                            .foregroundStyle(EaseTokens.ink)
                                        Text("Total duration · \(m.duration)")
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }

                                    Spacer()

                                    Button {
                                        playbackSpeed = playbackSpeed == "1.0×" ? "1.5×" : (playbackSpeed == "1.5×" ? "2.0×" : "1.0×")
                                    } label: {
                                        Text(playbackSpeed)
                                            .font(.caption2.weight(.bold).monospacedDigit())
                                            .foregroundStyle(EaseTokens.ink)
                                            .frame(minWidth: 44)
                                            .frame(height: 28)
                                            .background(EaseTokens.surfaceMuted)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }

                                Slider(value: $playbackProgress, in: 0...1)
                                    .tint(EaseTokens.coral)

                                HStack {
                                    Text(formatSeconds(currentSec))
                                    Spacer()
                                    Text(m.duration)
                                }
                                .font(.caption2.weight(.semibold).monospacedDigit())
                                .foregroundStyle(EaseTokens.inkSecondary)

                                HStack(spacing: 24) {
                                    Button {
                                        let step = Double(15) / Double(max(1, totalSec))
                                        playbackProgress = max(0, playbackProgress - step)
                                    } label: {
                                        Image(systemName: "gobackward.15")
                                            .font(.title3.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        withAnimation(EaseTokens.springAnimation) {
                                            isPlaying.toggle()
                                        }
                                    } label: {
                                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                            .font(.system(size: 16, weight: .bold))
                                            .foregroundStyle(.white)
                                            .frame(width: 44, height: 44)
                                            .background(EaseTokens.ink)
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        let step = Double(15) / Double(max(1, totalSec))
                                        playbackProgress = min(1, playbackProgress + step)
                                    } label: {
                                        Image(systemName: "goforward.15")
                                            .font(.title3.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.top, 2)
                            }
                            .padding(16)
                            .easeCard(cornerRadius: 20)
                            .padding(.bottom, 14)

                            let lines = transcriptLines(for: m)
                            let speakerNumbers = speakerNumberMap(for: lines)
                            VStack(spacing: 12) {
                                ForEach(Array(lines.enumerated()), id: \.element.id) { idx, line in
                                    let isLineActive = activeTranscriptLineId == line.id && isPlaying
                                    let sNum = speakerNumbers[line.speaker] ?? ((idx % 4) + 1)
                                    let nextTs = idx + 1 < lines.count ? lines[idx + 1].timestamp : m.duration
                                    let timeLabel = "\(line.timestamp) – \(nextTs)"

                                    TranscriptSpeakerCard(
                                        timeLabel: timeLabel,
                                        speaker: line.speaker,
                                        initials: participantInitials(for: line.speaker),
                                        dotColor: speakerColor(index: sNum - 1),
                                        text: line.text,
                                        isActive: isLineActive,
                                        availableSpeakers: m.participants,
                                        onSelectSpeaker: { newName in
                                            store.updateTranscriptSpeaker(
                                                meetingId: m.id,
                                                lineId: line.id,
                                                newSpeaker: newName,
                                                fallbackLines: lines
                                            )
                                        },
                                        onCustomSpeaker: {
                                            customSpeakerName = line.speaker
                                            editingSpeakerLine = line
                                        },
                                        onPlayTap: {
                                            let lineSec = secondsFromTimestamp(line.timestamp)
                                            playbackProgress = min(1, max(0, Double(lineSec) / Double(max(1, totalSec))))
                                            if activeTranscriptLineId == line.id {
                                                isPlaying.toggle()
                                            } else {
                                                activeTranscriptLineId = line.id
                                                isPlaying = true
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.bottom, 20)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
                .task(id: isPlaying) {
                    while isPlaying && !Task.isCancelled {
                        try? await Task.sleep(for: .milliseconds(250))
                        if isPlaying && !Task.isCancelled {
                            playbackProgress = playbackProgress >= 1 ? 0 : playbackProgress + 0.015
                        }
                    }
                }
                .navigationTitle("Minutes")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            showShareSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(EaseTokens.ink)
                        }
                        .accessibilityLabel("Share Minutes")

                        Menu {
                            Button {
                                draftMeetingTitle = m.title
                                showRenameAlert = true
                            } label: {
                                Label("Rename Meeting", systemImage: "pencil")
                            }

                            Button {
                                if m.participants.isEmpty {
                                    pendingLabelAfterAdd = true
                                    showAllParticipants = true
                                } else {
                                    showLabelSpeakersSheet = true
                                }
                            } label: {
                                Label("Label Speakers", systemImage: "waveform.and.person.filled")
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(EaseTokens.ink)
                        }
                        .accessibilityLabel("Meeting Options")
                    }
                }
                .sheet(isPresented: $showShareSheet) {
                    NativeStyleMinutesShareSheet(meeting: m)
                        .environment(store)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                        .presentationCornerRadius(32)
                }
                .sheet(isPresented: $showAllParticipants, onDismiss: {
                    if pendingLabelAfterAdd {
                        pendingLabelAfterAdd = false
                        if let updated = store.meeting(for: m.id),
                           !updated.participants.isEmpty,
                           !updated.speakersLabeled {
                            showLabelSpeakersSheet = true
                        }
                    }
                }) {
                    NavigationStack {
                        ContactsPickerView(
                            selectedMembers: Binding(
                                get: { store.meeting(for: m.id)?.participants ?? m.participants },
                                set: { store.setParticipants($0, for: m.id) }
                            )
                        )
                        .environment(store)
                    }
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
                }
                .sheet(isPresented: $showLabelSpeakersSheet) {
                    LabelSpeakersSheet(
                        meetingId: m.id,
                        lines: transcriptLines(for: m),
                        onSave: { mapping in
                            store.applySpeakerLabels(
                                meetingId: m.id,
                                mapping: mapping,
                                fallbackLines: transcriptLines(for: m)
                            )
                        }
                    )
                    .environment(store)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
                }
                .alert("Rename Meeting", isPresented: $showRenameAlert) {
                    TextField("Meeting title", text: $draftMeetingTitle)
                    Button("Save") {
                        store.renameMeeting(id: m.id, title: draftMeetingTitle)
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("Enter a new title for this meeting.")
                }
                .alert(
                    "Edit Speaker Name",
                    isPresented: Binding(
                        get: { editingSpeakerLine != nil },
                        set: { if !$0 { editingSpeakerLine = nil } }
                    )
                ) {
                    TextField("Speaker name", text: $customSpeakerName)
                    Button("Save") {
                        if let line = editingSpeakerLine {
                            store.updateTranscriptSpeaker(
                                meetingId: m.id,
                                lineId: line.id,
                                newSpeaker: customSpeakerName,
                                fallbackLines: transcriptLines(for: m)
                            )
                        }
                        editingSpeakerLine = nil
                    }
                    Button("Cancel", role: .cancel) {
                        editingSpeakerLine = nil
                    }
                } message: {
                    Text("Update the speaker name for this transcript segment.")
                }
            }
        }
    }

    private func splitSummarySentences(_ summary: String) -> (lead: String?, points: [String]) {
        let raw = summary
            .split(separator: ".", omittingEmptySubsequences: true)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { $0.hasSuffix(".") ? $0 : "\($0)." }

        guard let first = raw.first else {
            return (summary.isEmpty ? nil : summary, [])
        }
        return (first, Array(raw.dropFirst()))
    }

    private func participantInitials(for name: String) -> String {
        let parts = name.split(separator: " ")
        let first = parts.first?.prefix(1) ?? ""
        let last = parts.dropFirst().first?.prefix(1) ?? ""
        return "\(first)\(last)".uppercased()
    }

    private func speakerColor(index: Int) -> Color {
        switch index % 3 {
        case 0: return EaseTokens.coral
        case 1: return EaseTokens.lilacDeep
        default: return EaseTokens.green
        }
    }

    private func totalSeconds(for duration: String) -> Int {
        let digits = duration.components(separatedBy: CharacterSet.decimalDigits.inverted)
            .compactMap { Int($0) }
        if digits.count >= 2 {
            return digits[0] * 60 + digits[1]
        } else if let mins = digits.first {
            return mins * 60
        }
        return 34 * 60
    }

    private func secondsFromTimestamp(_ ts: String) -> Int {
        let parts = ts.split(separator: ":").compactMap { Int($0) }
        if parts.count == 2 {
            return parts[0] * 60 + parts[1]
        }
        return 0
    }

    private func formatSeconds(_ total: Int) -> String {
        let mins = max(0, total) / 60
        let secs = max(0, total) % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    private func minuteLabel(for ts: String) -> String {
        let parts = ts.split(separator: ":").compactMap { Int($0) }
        let minVal = parts.first ?? 0
        return String(format: "%02d:00 – %02d:00", minVal, minVal + 1)
    }

    private func speakerNumberMap(for lines: [TranscriptLine]) -> [String: Int] {
        var map: [String: Int] = [:]
        var next = 1
        for line in lines {
            if map[line.speaker] == nil {
                map[line.speaker] = next
                next += 1
            }
        }
        return map
    }

    private func transcriptLines(for m: Meeting) -> [TranscriptLine] {
        if !m.transcript.isEmpty {
            return m.transcript
        }
        var lines: [TranscriptLine] = [
            TranscriptLine(
                id: "f1",
                timestamp: "04:12",
                speaker: m.participants.first ?? "Speaker 1",
                text: m.summary
            )
        ]
        if !m.quote.isEmpty {
            lines.append(
                TranscriptLine(
                    id: "f2",
                    timestamp: "14:22",
                    speaker: m.participants.dropFirst().first ?? "Speaker 2",
                    text: m.quote.replacingOccurrences(of: "“", with: "").replacingOccurrences(of: "”", with: "")
                )
            )
        }
        if let decision = m.decisions.first {
            lines.append(
                TranscriptLine(
                    id: "f3",
                    timestamp: "26:40",
                    speaker: m.participants.first ?? "Speaker 1",
                    text: "Agreed: \(decision)"
                )
            )
        }
        return lines
    }
}

private struct ParticipantsShowcaseStrip: View {
    let participants: [String]
    let hostName: String
    @Binding var isExpanded: Bool
    let colorProvider: (Int) -> Color

    private func initials(for name: String) -> String {
        let parts = name.split(separator: " ")
        let first = parts.first?.prefix(1) ?? ""
        let last = parts.dropFirst().first?.prefix(1) ?? ""
        return "\(first)\(last)".uppercased()
    }

    private var summaryLine: String {
        let names = participants.prefix(2).map { $0.split(separator: " ").first.map(String.init) ?? $0 }
        let remaining = participants.count - names.count
        if remaining > 0 {
            return "\(names.joined(separator: ", ")) +\(remaining) others"
        }
        return names.joined(separator: " & ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(EaseTokens.springAnimation) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    HStack(spacing: -10) {
                        ForEach(Array(participants.prefix(4).enumerated()), id: \.offset) { idx, name in
                            Text(initials(for: name))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(colorProvider(idx))
                                .clipShape(Circle())
                                .overlay(
                                    Circle()
                                        .stroke(EaseTokens.surface, lineWidth: 2.5)
                                )
                                .zIndex(Double(10 - idx))
                        }
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(summaryLine)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(EaseTokens.ink)
                            .lineLimit(1)

                        Text("\(participants.count) participants")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(EaseTokens.inkSecondary)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(EaseTokens.inkSecondary)
                        .frame(width: 28, height: 28)
                        .background(EaseTokens.surfaceMuted)
                        .clipShape(Circle())
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()
                    .overlay(EaseTokens.border)
                    .padding(.horizontal, 14)

                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                    spacing: 10
                ) {
                    ForEach(Array(participants.enumerated()), id: \.offset) { idx, name in
                        let isHost = name == hostName
                        HStack(spacing: 9) {
                            Text(initials(for: name))
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 28, height: 28)
                                .background(colorProvider(idx))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 1) {
                                Text(name)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(EaseTokens.ink)
                                    .lineLimit(1)

                                if isHost {
                                    Text("Host")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(EaseTokens.coralDeep)
                                }
                            }

                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(EaseTokens.surfaceMuted.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .easeCard(cornerRadius: 20)
    }
}

private struct NativeStyleMinutesShareSheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meeting: Meeting

    @State private var showLinkSharing = false
    @State private var linkCopied = false
    @State private var invitedOnly = true
    @State private var showSystemShare = false

    private var shareURLString: String {
        let slug = meeting.title
            .lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "&", with: "and")
        return "meetree.app/m/\(slug)"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0xF2F2F7).ignoresSafeArea()

                if showLinkSharing {
                    // Link Sharing View (opened from "More")
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Share beyond Meetree")
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(EaseTokens.ink)
                                Text("Send a link to anyone — even if they don’t use the app.")
                                    .font(.subheadline)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                            }

                            VStack(spacing: 0) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(meeting.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(EaseTokens.ink)
                                    Text("Meeting minutes · PDF · 1 page")
                                        .font(.caption)
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(15)

                                Divider().padding(.leading, 15)

                                HStack {
                                    Text(shareURLString)
                                        .font(.subheadline)
                                        .foregroundStyle(EaseTokens.ink)
                                        .lineLimit(1)
                                    Spacer()
                                    Button(linkCopied ? "Copied" : "Copy") {
                                        UIPasteboard.general.string = "https://\(shareURLString)"
                                        withAnimation(EaseTokens.springAnimation) {
                                            linkCopied = true
                                        }
                                        store.showToast("Share link copied")
                                    }
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(linkCopied ? EaseTokens.green : EaseTokens.coralDeep)
                                }
                                .padding(15)
                            }
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                            VStack(alignment: .leading, spacing: 8) {
                                Text("WHO CAN OPEN")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .padding(.horizontal, 4)

                                Button {
                                    withAnimation(EaseTokens.springAnimation) {
                                        invitedOnly.toggle()
                                    }
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(invitedOnly ? "Only invited people" : "Anyone with the link")
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(EaseTokens.ink)
                                            Text(invitedOnly ? "Restricted to meeting participants" : "Public read-only minutes access")
                                                .font(.caption)
                                                .foregroundStyle(EaseTokens.inkSecondary)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }
                                    .padding(15)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }

                            Button {
                                showSystemShare = true
                            } label: {
                                Label("More Share Options…", systemImage: "square.and.arrow.up")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(EaseTokens.ink)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(18)
                    }
                    .navigationTitle("Share Link")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                withAnimation(EaseTokens.springAnimation) {
                                    showLinkSharing = false
                                }
                            } label: {
                                Image(systemName: "chevron.left")
                            }
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button(role: .cancel) { dismiss() } label: {
                                Image(systemName: "xmark")
                            }
                        }
                    }
                } else {
                    // Main Native-Style iOS Share Sheet (AirDrop · Mail · WhatsApp · More)
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 18) {
                            // Document Header
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.white)
                                    .frame(width: 44, height: 52)
                                    .overlay(
                                        Image(systemName: "doc.text")
                                            .font(.title3)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    )
                                    .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(meeting.title) — Minutes")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(EaseTokens.ink)
                                        .lineLimit(1)
                                    Text("PDF Document · 1 page")
                                        .font(.caption)
                                        .foregroundStyle(EaseTokens.inkSecondary)
                                }

                                Spacer()

                                Button {
                                    dismiss()
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.caption.weight(.bold))
                                        .foregroundStyle(EaseTokens.ink)
                                        .frame(width: 30, height: 30)
                                        .background(Color.white)
                                        .clipShape(Circle())
                                        .shadow(color: Color.black.opacity(0.06), radius: 3, y: 1)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.top, 14)

                            // Share Targets: Real iOS AirDrop · Messages · Mail · WhatsApp · More (Link Sharing)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ShareAppButton(title: "AirDrop") {
                                        dismiss()
                                        store.showToast("Ready to send via AirDrop")
                                    } icon: {
                                        AirDropRealIcon()
                                    }

                                    ShareAppButton(title: "Messages") {
                                        dismiss()
                                        store.showToast("Shared via Messages")
                                    } icon: {
                                        MessagesRealIcon()
                                    }

                                    ShareAppButton(title: "Mail") {
                                        dismiss()
                                        store.showToast("Opened Mail draft with PDF")
                                    } icon: {
                                        MailRealIcon()
                                    }

                                    ShareAppButton(title: "WhatsApp") {
                                        dismiss()
                                        store.showToast("Shared via WhatsApp")
                                    } icon: {
                                        WhatsAppRealIcon()
                                    }

                                    ShareAppButton(title: "More") {
                                        withAnimation(EaseTokens.springAnimation) {
                                            showLinkSharing = true
                                        }
                                    } icon: {
                                        ZStack {
                                            Circle()
                                                .fill(Color.white)
                                                .frame(width: 56, height: 56)
                                                .shadow(color: Color.black.opacity(0.08), radius: 5, y: 2)
                                            Image(systemName: "ellipsis")
                                                .font(.title3.weight(.bold))
                                                .foregroundStyle(EaseTokens.ink)
                                        }
                                    }
                                }
                                .padding(.horizontal, 2)
                            }

                            // Native Grouped Action Rows
                            VStack(spacing: 0) {
                                Button {
                                    dismiss()
                                    store.showToast("Saved PDF to Files")
                                } label: {
                                    ShareActionRow(icon: "folder", title: "Save to Files")
                                }
                                .buttonStyle(.plain)

                                Divider().padding(.leading, 50)

                                Button {
                                    dismiss()
                                    store.showToast("Preparing print preview")
                                } label: {
                                    ShareActionRow(icon: "printer", title: "Print")
                                }
                                .buttonStyle(.plain)

                                Divider().padding(.leading, 50)

                                Button {
                                    dismiss()
                                    store.push(.actionItems(meetingId: meeting.id))
                                } label: {
                                    ShareActionRow(icon: "paperplane", title: "Send Tasks to…")
                                }
                                .buttonStyle(.plain)

                                Divider().padding(.leading, 50)

                                Button {
                                    withAnimation(EaseTokens.springAnimation) {
                                        showLinkSharing = true
                                    }
                                } label: {
                                    ShareActionRow(icon: "link", title: "Share Link")
                                }
                                .buttonStyle(.plain)
                            }
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 24)
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
            }
        }
        .sheet(isPresented: $showSystemShare) {
            NativeMinutesShareSheet(meeting: meeting)
                .presentationDetents([.medium, .large])
        }
    }
}

private struct ShareAppButton<IconContent: View>: View {
    let title: String
    let action: () -> Void
    @ViewBuilder let icon: () -> IconContent

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                icon()
                Text(title)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(EaseTokens.ink)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct AirDropRealIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x5AC8FA), Color(hex: 0x007AFF)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 56, height: 56)
                .shadow(color: Color.black.opacity(0.08), radius: 5, y: 2)

            ForEach([38.0, 27.0, 16.0], id: \.self) { diameter in
                Circle()
                    .trim(from: 0.36, to: 1.14)
                    .stroke(Color.white.opacity(diameter == 38 ? 0.55 : (diameter == 27 ? 0.78 : 0.95)), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                    .frame(width: diameter, height: diameter)
                    .rotationEffect(.degrees(0))
            }

            Circle()
                .fill(.white)
                .frame(width: 7, height: 7)
        }
    }
}

private struct MessagesRealIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x67EB7B), Color(hex: 0x2FD158)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 56, height: 56)
                .shadow(color: Color.black.opacity(0.08), radius: 5, y: 2)

            Image(systemName: "message.fill")
                .font(.system(size: 27))
                .foregroundStyle(.white)
        }
    }
}

private struct MailRealIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x54AEFF), Color(hex: 0x007AFF)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 56, height: 56)
                .shadow(color: Color.black.opacity(0.08), radius: 5, y: 2)

            // Crisp iOS Mail envelope
            ZStack {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(.white)
                    .frame(width: 34, height: 24)

                Path { p in
                    p.move(to: CGPoint(x: 1, y: 2))
                    p.addLine(to: CGPoint(x: 17, y: 14))
                    p.addLine(to: CGPoint(x: 33, y: 2))
                }
                .stroke(Color(hex: 0x2187FF), style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round))
                .frame(width: 34, height: 24)
            }
        }
    }
}

private struct WhatsAppRealIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0x5FF578), Color(hex: 0x25D366)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 56, height: 56)
                .shadow(color: Color.black.opacity(0.08), radius: 5, y: 2)

            // Outer white WhatsApp speech ring + phone handset
            ZStack {
                Circle()
                    .stroke(.white, lineWidth: 3.2)
                    .frame(width: 31, height: 31)

                // Speech tail
                Path { p in
                    p.move(to: CGPoint(x: 3, y: 24))
                    p.addLine(to: CGPoint(x: 0, y: 31))
                    p.addLine(to: CGPoint(x: 8, y: 28))
                    p.closeSubpath()
                }
                .fill(.white)
                .frame(width: 31, height: 31)

                Image(systemName: "phone.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
    }
}

private struct ShareActionRow: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(EaseTokens.ink)
                .frame(width: 24)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(EaseTokens.ink)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }
}

private struct NativeMinutesShareSheet: UIViewControllerRepresentable {
    let meeting: Meeting

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let items: [Any]
        if let pdfURL = renderMinutesPDF() {
            items = [pdfURL]
        } else {
            items = ["\(meeting.title) — Minutes\n\n\(meeting.summary)"]
        }
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}

    private func renderMinutesPDF() -> URL? {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                .foregroundColor: UIColor.label
            ]
            let metaAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12, weight: .medium),
                .foregroundColor: UIColor.secondaryLabel
            ]
            let bodyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14, weight: .regular),
                .foregroundColor: UIColor.label
            ]

            "\(meeting.title) — Minutes".draw(in: CGRect(x: 40, y: 48, width: 532, height: 40), withAttributes: titleAttrs)
            "\(meeting.date) · \(meeting.participants.joined(separator: ", "))".draw(in: CGRect(x: 40, y: 86, width: 532, height: 24), withAttributes: metaAttrs)
            "Summary\n\(meeting.summary)".draw(in: CGRect(x: 40, y: 126, width: 532, height: 200), withAttributes: bodyAttrs)

            if !meeting.decisions.isEmpty {
                let decText = "Decisions\n• " + meeting.decisions.joined(separator: "\n• ")
                decText.draw(in: CGRect(x: 40, y: 310, width: 532, height: 220), withAttributes: bodyAttrs)
            }
        }

        let safeTitle = meeting.title
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(safeTitle) — Minutes.pdf")
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}

private struct MinutesShareSheet: View {
    @Environment(MeetreeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let meeting: Meeting

    @State private var syncedParticipants: Set<String> = []

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        // Export & Cross-platform Share Options
                        VStack(spacing: 0) {
                            Button {
                                dismiss()
                                store.showToast("MoM PDF exported for “\(meeting.title)”")
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "doc.richtext.fill")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(EaseTokens.coralDeep)
                                        .frame(width: 34, height: 34)
                                        .background(EaseTokens.coralSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Send as PDF")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                        Text("Formatted summary, decisions & action items")
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkTertiary)
                                }
                                .padding(14)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            Divider().padding(.leading, 60)

                            Button {
                                dismiss()
                                store.showToast("Shareable web link copied")
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "link")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(EaseTokens.lilacDeep)
                                        .frame(width: 34, height: 34)
                                        .background(EaseTokens.lilacSoft)
                                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Share Link (Other Platforms)")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(EaseTokens.ink)
                                        Text("Copy link for Slack, Teams, WhatsApp or email")
                                            .font(.caption)
                                            .foregroundStyle(EaseTokens.inkSecondary)
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(EaseTokens.inkTertiary)
                                }
                                .padding(14)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .easeCard(cornerRadius: 20)

                        // Sync with App Participants
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Sync to Meetree Participants")
                                    .font(.footnote.weight(.bold))
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                Spacer()
                                Button("Sync All") {
                                    withAnimation(EaseTokens.springAnimation) {
                                        syncedParticipants = Set(meeting.participants)
                                    }
                                    store.showToast("Synced MoM with all app participants")
                                }
                                .font(.caption.weight(.bold))
                                .foregroundStyle(EaseTokens.coralDeep)
                            }
                            .padding(.horizontal, 4)

                            VStack(spacing: 0) {
                                ForEach(Array(meeting.participants.enumerated()), id: \.offset) { idx, person in
                                    let isSynced = syncedParticipants.contains(person)
                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(EaseTokens.lilacSoft)
                                            .frame(width: 32, height: 32)
                                            .overlay(
                                                Text(String(person.prefix(1)))
                                                    .font(.caption.weight(.bold))
                                                    .foregroundStyle(EaseTokens.lilacDeep)
                                            )

                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(person)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundStyle(EaseTokens.ink)
                                            Text("On Meetree · Auto-sync MoM")
                                                .font(.caption2)
                                                .foregroundStyle(EaseTokens.inkSecondary)
                                        }

                                        Spacer()

                                        Button {
                                            withAnimation(EaseTokens.springAnimation) {
                                                if isSynced {
                                                    syncedParticipants.remove(person)
                                                } else {
                                                    syncedParticipants.insert(person)
                                                    store.showToast("Synced with \(person)")
                                                }
                                            }
                                        } label: {
                                            Text(isSynced ? "Synced" : "Sync")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(isSynced ? Color(hex: 0x1E5940) : EaseTokens.ink)
                                                .padding(.horizontal, 12)
                                                .frame(height: 28)
                                                .background(isSynced ? EaseTokens.greenSoft : EaseTokens.surfaceMuted)
                                                .clipShape(Capsule())
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 11)

                                    if idx < meeting.participants.count - 1 {
                                        Divider().padding(.leading, 58)
                                    }
                                }
                            }
                            .easeCard(cornerRadius: 20)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Share Minutes")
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

private struct TranscriptSpeakerCard: View {
    let timeLabel: String
    let speaker: String
    let initials: String
    let dotColor: Color
    let text: String
    let isActive: Bool
    let availableSpeakers: [String]
    let onSelectSpeaker: (String) -> Void
    let onCustomSpeaker: () -> Void
    let onPlayTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(initials)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(dotColor)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Menu {
                        ForEach(availableSpeakers, id: \.self) { participant in
                            Button {
                                onSelectSpeaker(participant)
                            } label: {
                                if participant == speaker {
                                    Label(participant, systemImage: "checkmark")
                                } else {
                                    Text(participant)
                                }
                            }
                        }

                        Divider()

                        Button {
                            onCustomSpeaker()
                        } label: {
                            Label("Edit Name...", systemImage: "pencil")
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(speaker)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(EaseTokens.ink)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(EaseTokens.inkSecondary)
                        }
                    }

                    Text(timeLabel)
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(isActive ? EaseTokens.coralDeep : EaseTokens.inkSecondary)
                }

                Spacer()

                Button(action: onPlayTap) {
                    Image(systemName: isActive ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title2)
                        .foregroundStyle(isActive ? EaseTokens.coral : EaseTokens.inkSecondary.opacity(0.6))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Play segment at \(timeLabel)")
            }

            Text(text)
                .font(.subheadline)
                .lineSpacing(4)
                .foregroundStyle(EaseTokens.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isActive ? Color(hex: 0xFFF7F4) : EaseTokens.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(isActive ? EaseTokens.coral.opacity(0.35) : EaseTokens.border, lineWidth: isActive ? 1.2 : 0.8)
        )
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
    }
}

private struct LabelSpeakersSheet: View {
    @Environment(MeetreeStore.self) private var store
    let meetingId: String
    let lines: [TranscriptLine]
    let onSave: ([String: String]) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var mapping: [String: String] = [:]
    @State private var playingSampleSpeaker: String? = nil

    private var participants: [String] {
        store.meeting(for: meetingId)?.participants ?? []
    }

    private var detectedSpeakers: [(speaker: String, sample: TranscriptLine)] {
        var seen = Set<String>()
        var result: [(String, TranscriptLine)] = []
        for line in lines where !seen.contains(line.speaker) {
            seen.insert(line.speaker)
            result.append((line.speaker, line))
        }
        return result
    }

    private let dotColors: [Color] = [EaseTokens.coral, EaseTokens.lilacDeep, EaseTokens.green, EaseTokens.coralDeep]

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientCanvas()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Listen to a quick voice clip and select which participant spoke.")
                            .font(.subheadline)
                            .foregroundStyle(EaseTokens.inkSecondary)
                            .padding(.horizontal, 4)

                        ForEach(Array(detectedSpeakers.enumerated()), id: \.element.speaker) { idx, entry in
                            let currentChoice = mapping[entry.speaker]
                            let isPlayingSample = playingSampleSpeaker == entry.speaker

                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    HStack(spacing: 8) {
                                        Circle()
                                            .fill(dotColors[idx % dotColors.count])
                                            .frame(width: 9, height: 9)
                                        Text(entry.speaker)
                                            .font(.subheadline.weight(.bold))
                                            .foregroundStyle(EaseTokens.ink)
                                    }

                                    Spacer()

                                    Button {
                                        withAnimation(EaseTokens.springAnimation) {
                                            playingSampleSpeaker = isPlayingSample ? nil : entry.speaker
                                        }
                                    } label: {
                                        Label(
                                            isPlayingSample ? "Playing · \(entry.sample.timestamp)" : "Play sample · \(entry.sample.timestamp)",
                                            systemImage: isPlayingSample ? "pause.fill" : "play.fill"
                                        )
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(isPlayingSample ? .white : EaseTokens.coralDeep)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(isPlayingSample ? EaseTokens.coralDeep : EaseTokens.coralSoft)
                                        .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }

                                Text("“\(entry.sample.text)”")
                                    .font(.footnote)
                                    .foregroundStyle(EaseTokens.inkSecondary)
                                    .lineLimit(2)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(participants, id: \.self) { participant in
                                            let isSelected = currentChoice == participant
                                            Button {
                                                withAnimation(EaseTokens.springAnimation) {
                                                    mapping[entry.speaker] = participant
                                                }
                                            } label: {
                                                HStack(spacing: 5) {
                                                    if isSelected {
                                                        Image(systemName: "checkmark")
                                                            .font(.caption2.weight(.bold))
                                                    }
                                                    Text(participant)
                                                        .font(.caption.weight(.semibold))
                                                }
                                                .foregroundStyle(isSelected ? .white : EaseTokens.ink)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 7)
                                                .background(isSelected ? EaseTokens.ink : EaseTokens.surfaceMuted)
                                                .clipShape(Capsule())
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                            .padding(16)
                            .easeCard(cornerRadius: 20)
                        }

                        Button {
                            onSave(mapping)
                            dismiss()
                        } label: {
                            Text("Save Speaker Labels")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(mapping.isEmpty ? EaseTokens.ink.opacity(0.4) : EaseTokens.ink)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .disabled(mapping.isEmpty)
                        .padding(.top, 6)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Label Speakers")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                for entry in detectedSpeakers {
                    if participants.contains(entry.speaker) {
                        mapping[entry.speaker] = entry.speaker
                    }
                }
            }
        }
    }
}
