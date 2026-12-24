import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class MeetreeStore {
    var showOnboarding: Bool = true
    var path: [MeetreeRoute] = []
    var activeSheet: ActiveSheet?
    var toastMessage: String?
    var askBarText: String = ""
    var isAskBarCollapsed: Bool = false

    var shouldShowGlobalAskBar: Bool {
        !showOnboarding && path.isEmpty
    }

    var calView: CalendarViewMode = .month
    var selectedDateKey: String = MeetreeStore.todayKey

    var watchSync: Bool = true
    var watchPaired: Bool = true
    var siriEnabled: Bool = true
    var calendarRemindersSync: Bool = true
    var actionButtonShortcutAdded: Bool = false
    var controlCenterShortcutAdded: Bool = false
    var autoTranscribe: Bool = true
    var smartHighlights: Bool = true
    var hapticBookmarks: Bool = true
    var notificationsEnabled: Bool = true
    var asanaConnected: Bool = false
    var asanaWorkspace: String = ""
    var asanaProject: String = ""
    var jiraConnected: Bool = false
    var jiraDomain: String = ""
    var jiraProjectKey: String = ""
    var hapticTrigger: Int = 0

    var profile = ProfileInfo(
        name: "Aarav Sharma",
        initials: "AS",
        email: "aarav@meetree.ai",
        role: "Product Lead",
        plan: "Meetree Pro",
        privacy: .onDevice
    )

    var threads: [MeetingThread] = [
        MeetingThread(
            id: "t1",
            tone: .coral,
            name: "Website Revamp",
            brief: "Checkout flow & typography sign-off.",
            lastDate: "Yesterday"
        ),
        MeetingThread(
            id: "t2",
            tone: .lilac,
            name: "Series A Diligence",
            brief: "Net retention audit & ESOP pool review.",
            lastDate: "2d ago"
        ),
        MeetingThread(
            id: "t3",
            tone: .ink,
            name: "Q4 Hiring Loop",
            brief: "Staff backend debrief & comp alignment.",
            lastDate: "4d ago"
        ),
        MeetingThread(
            id: "t4",
            tone: .coral,
            name: "Pricing Experiment",
            brief: "Pro vs Team annual tier brainstorm.",
            lastDate: "5d ago"
        )
    ]

    var meetings: [Meeting] = [
        Meeting(
            id: "m1",
            title: "Design System & Checkout Flow",
            agenda: "Review mobile Safari checkout drop-off metrics\nSimplify UPI intent one-tap retry flow\nConfirm design token freeze window",
            venue: "Studio Room 3B · HQ",
            domain: "Product & Design",
            date: "Yesterday, 4:30 PM",
            duration: "34m",
            threadId: "t1",
            reviewed: false,
            participants: ["Aarav Sharma", "Priya Nair", "Rohan Verma"],
            quote: "“Keep error lines calm—no bank codes. Users just need to retry UPI in one tap.”",
            quoteBy: "Aarav · 14:22",
            summary: "Reviewed updated checkout screens and mobile Safari behavior. Agreed to simplify UPI intent selection to cut drop-offs.",
            decisions: [
                "Sticky compact header on mobile checkout.",
                "Freeze design tokens Thursday 6 PM."
            ],
            claims: [
                "Simplifying UPI intent cuts mobile Safari checkout drop-offs.",
                "Revised UPI intent specs will be ready before Thursday token freeze."
            ],
            openQuestions: [
                "Should guest checkout trigger OTP before or after address entry?"
            ],
            actionItems: [
                ActionItem(
                    id: "a1",
                    text: "Share revised UPI intent specs with frontend",
                    owner: "Priya Nair",
                    dueLabel: "Due tomorrow",
                    done: false,
                    important: true,
                    comments: [
                        TaskComment(id: "cm1", author: "Priya Nair", text: "Exporting Figma redlines and iOS tap targets tonight.", timestamp: "2h ago")
                    ]
                ),
                ActionItem(
                    id: "a2",
                    text: "Verify fallback copy for failed card auth",
                    owner: "Aarav Sharma",
                    assignedBy: "Priya Nair",
                    dueLabel: "Due today",
                    done: false,
                    important: true,
                    comments: [
                        TaskComment(id: "cm2", author: "Priya Nair", text: "Keep retry message under two short lines.", timestamp: "Yesterday")
                    ]
                ),
                ActionItem(
                    id: "a1b",
                    text: "Lock mobile Safari sticky checkout header height",
                    owner: "Rohan Verma",
                    assignedBy: "Aarav Sharma",
                    done: true,
                    important: false
                )
            ],
            transcript: [
                TranscriptLine(id: "tr1", timestamp: "01:14", speaker: "Priya Nair", text: "Let's look at the mobile Safari checkout drop-off from yesterday's build."),
                TranscriptLine(id: "tr2", timestamp: "08:42", speaker: "Rohan Verma", text: "The sticky header helps, but the UPI intent sheet still takes two extra taps on iOS."),
                TranscriptLine(id: "tr3", timestamp: "14:22", speaker: "Aarav Sharma", text: "Keep error lines calm—no bank codes. Users just need to retry UPI in one tap."),
                TranscriptLine(id: "tr4", timestamp: "26:10", speaker: "Priya Nair", text: "Agreed. I'll share the revised UPI intent specs with frontend and freeze tokens Thursday 6 PM.")
            ]
        ),
        Meeting(
            id: "m2",
            title: "Information Architecture Kickoff",
            agenda: "Audit top-level navigation items\nConsolidate pricing & case study routes",
            venue: "Design Bay · Floor 3",
            domain: "Product & Design",
            date: "3 days ago",
            duration: "28m",
            threadId: "t1",
            reviewed: true,
            participants: ["Aarav Sharma", "Priya Nair"],
            quote: "“Trimming the nav from 7 items to 4 immediately made pricing feel effortless.”",
            quoteBy: "Priya · 09:10",
            summary: "Defined navigation hierarchy for marketing site and customer portal.",
            decisions: ["Single-column editorial layout for case studies."],
            claims: ["Reducing navigation from 7 to 4 items improves pricing discovery."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a5",
                    text: "Review mobile nav copy for pricing page",
                    owner: "Aarav Sharma",
                    assignedBy: "Priya Nair",
                    dueLabel: "Overdue",
                    done: true,
                    important: false
                ),
                ActionItem(
                    id: "a5b",
                    text: "Publish 4-item navigation sitemap in Figma",
                    owner: "Priya Nair",
                    assignedBy: "Aarav Sharma",
                    done: true,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m3",
            title: "Data Room & Cohort Audit",
            agenda: "Verify Q3 net retention numbers against auditor sheet\nFinalize 18-month retention cohort slide\nCheck gross margin bridge reconciliations",
            venue: "Executive Suite 2",
            domain: "Finance & Legal",
            date: "2 days ago",
            duration: "42m",
            threadId: "t2",
            reviewed: false,
            participants: ["Aarav Sharma", "Kabir Malhotra", "Neha Joshi"],
            quote: "“Lead the deck with 18-month retention cohorts—our strongest signal.”",
            quoteBy: "Kabir · 22:05",
            summary: "Walked through net retention cohorts and gross margin bridge before partner call.",
            decisions: ["Lead with 18-month cohort retention slide."],
            openQuestions: ["Confirm whether ESOP expansion hits Q4 or Q1 cap table."],
            actionItems: [
                ActionItem(
                    id: "a3",
                    text: "Upload reconciled net retention sheet",
                    owner: "Neha Joshi",
                    assignedBy: "Aarav Sharma",
                    dueLabel: "Overdue",
                    done: true,
                    important: false
                ),
                ActionItem(
                    id: "a3b",
                    text: "Export 18-month retention slide to PDF deck",
                    owner: "Kabir Malhotra",
                    assignedBy: "Aarav Sharma",
                    done: false,
                    important: false
                )
            ],
            transcript: [
                TranscriptLine(id: "tr5", timestamp: "03:18", speaker: "Aarav Sharma", text: "Before the partner call, let's verify the Q3 net retention numbers against the auditor sheet."),
                TranscriptLine(id: "tr6", timestamp: "15:40", speaker: "Neha Joshi", text: "Gross margin bridge is reconciled. I just need to upload the updated net retention tab."),
                TranscriptLine(id: "tr7", timestamp: "22:05", speaker: "Kabir Malhotra", text: "Lead the deck with 18-month retention cohorts—our strongest signal.")
            ]
        ),
        Meeting(
            id: "m5",
            title: "Legal & ESOP Pool Alignment",
            agenda: "Review post-round 10% option pool model\nAlign term sheet definitions with counsel",
            venue: "Boardroom 2",
            domain: "Finance & Legal",
            date: "5 days ago",
            duration: "31m",
            threadId: "t2",
            reviewed: true,
            participants: ["Aarav Sharma", "Kabir Malhotra"],
            quote: "“Keep option pool expansion clean at 10% post-round so modeling stays transparent.”",
            quoteBy: "Kabir · 18:40",
            summary: "Aligned with outside counsel on option pool sizing and term sheet definitions.",
            decisions: ["Target 10% post-round option pool in pro-forma cap table."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a6",
                    text: "Confirm ESOP pool cap-table timing with legal",
                    owner: "Aarav Sharma",
                    assignedBy: "Kabir Malhotra",
                    done: false,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m9",
            title: "Investor Metrics Pre-Read",
            agenda: "Cut gross margin bridge down to 2 slides\nSet pre-read distribution schedule",
            venue: "Conference Room B",
            domain: "Finance & Legal",
            date: "6 days ago",
            duration: "24m",
            threadId: "t2",
            reviewed: true,
            participants: ["Aarav Sharma", "Kabir Malhotra", "Neha Joshi"],
            quote: "“Keep gross margin bridge concise—two slides max.”",
            quoteBy: "Kabir · 12:10",
            summary: "Finalized pre-read slides for Series A partner sync.",
            decisions: ["Share updated deck 24 hours ahead."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a7",
                    text: "Send partner pre-read link 24 hours ahead",
                    owner: "Neha Joshi",
                    assignedBy: "Kabir Malhotra",
                    done: true,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m6",
            title: "Staff Backend Debrief — Panel A",
            agenda: "Compare distributed lock rubric scores\nDecide founder & comp loop advancement",
            venue: "Conference Room A",
            domain: "Hiring",
            date: "4 days ago",
            duration: "26m",
            threadId: "t3",
            reviewed: true,
            participants: ["Aarav Sharma", "Rohan Verma", "Neha Joshi"],
            quote: "“Distributed lock tradeoffs were crisp—strong staff-level ownership.”",
            quoteBy: "Rohan · 11:15",
            summary: "Reviewed system design rubric scores for final two staff backend candidates.",
            decisions: ["Advance both candidates to founder culture & comp sync."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a4",
                    text: "Approve final staff backend comp band",
                    owner: "Aarav Sharma",
                    assignedBy: "Rohan Verma",
                    done: true,
                    important: false
                ),
                ActionItem(
                    id: "a4b",
                    text: "Schedule founder culture round for both finalists",
                    owner: "Neha Joshi",
                    assignedBy: "Rohan Verma",
                    done: false,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m7",
            title: "Q4 Engineering Headcount Calibration",
            agenda: "Balance generalist vs specialist backend ratio\nLock Q4 staff offer budget",
            venue: "Boardroom 1 · HQ",
            domain: "Hiring",
            date: "1 week ago",
            duration: "38m",
            threadId: "t3",
            reviewed: true,
            participants: ["Aarav Sharma", "Rohan Verma"],
            quote: "“Two senior generalist hires beat four uncalibrated specialists right now.”",
            quoteBy: "Aarav · 24:12",
            summary: "Set Q4 hiring bands and interview loop structure across core platform teams.",
            decisions: ["Cap Q4 backend offers at two staff-band openings."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a8",
                    text: "Update staff backend scorecard in ATS",
                    owner: "Rohan Verma",
                    assignedBy: "Aarav Sharma",
                    done: true,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m8",
            title: "Annual Tier Packaging Brainstorm",
            agenda: "Compare Pro vs Team annual pricing split\nEvaluate 20% annual discount test",
            venue: "Studio Room 2A",
            domain: "Sales & Marketing",
            date: "5 days ago",
            duration: "19m",
            threadId: "t4",
            reviewed: true,
            participants: ["Aarav Sharma", "Priya Nair"],
            quote: "“Keep team seat pricing predictable with unlimited audio minutes.”",
            quoteBy: "Priya · 06:18",
            summary: "Early brainstorm on Pro vs Team annual pricing tiers.",
            decisions: ["Test 20% annual billing discount in Q1."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a9",
                    text: "Draft Q1 annual pricing comparison banner",
                    owner: "Priya Nair",
                    assignedBy: "Aarav Sharma",
                    done: false,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m11",
            title: "Enterprise Seat Tier Follow-up",
            agenda: "Define Pro vs Team feature gates\nConfirm SSO & audit log bundling",
            venue: "Meeting Pod 4",
            domain: "Sales & Marketing",
            date: "6 days ago",
            duration: "24m",
            threadId: "t4",
            reviewed: true,
            participants: ["Aarav Sharma", "Kabir Malhotra"],
            quote: "“Bundle SSO and audit logs only in the Team annual plan.”",
            quoteBy: "Kabir · 12:04",
            summary: "Finalized feature gating between Pro and Team annual plans.",
            decisions: ["Keep Pro self-serve; gate SSO under Team."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a10",
                    text: "Map SSO entitlement flag for Team tier",
                    owner: "Kabir Malhotra",
                    assignedBy: "Aarav Sharma",
                    done: true,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m4",
            title: "Vendor Sync — Cloud Telephony",
            agenda: "Inspect OTP latency under Airtel & Jio load\nPlan 7-day SIP failover test",
            venue: "Boardroom 3 · HQ",
            domain: "Engineering",
            date: "Today, 10:15 AM",
            duration: "22m",
            threadId: nil,
            reviewed: true,
            participants: ["Aarav Sharma", "Neha Joshi"],
            quote: "“OTP delivery stayed under 2.4s across Airtel and Jio during peak load.”",
            quoteBy: "Neha · 08:40",
            summary: "Evaluated SIP trunk reliability and edge latency for OTP delivery.",
            decisions: ["Run 7-day failover test before cutover."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a11",
                    text: "Monitor Airtel/Jio SIP failover logs for 7 days",
                    owner: "Neha Joshi",
                    assignedBy: "Aarav Sharma",
                    done: false,
                    important: false
                ),
                ActionItem(
                    id: "a12",
                    text: "Share vendor SLA benchmark with infra",
                    owner: "Aarav Sharma",
                    assignedBy: "Neha Joshi",
                    done: true,
                    important: false
                )
            ]
        ),
        Meeting(
            id: "m10",
            title: "Design Critique — Mobile Navigation",
            agenda: "Simplify bottom ask-bar interaction\nVerify native NavigationStack push/pop feel",
            venue: "Studio Room 3B",
            domain: "Product & Design",
            date: "3 days ago",
            duration: "31m",
            threadId: nil,
            reviewed: true,
            participants: ["Aarav Sharma", "Priya Nair", "Rohan Verma"],
            quote: "“Keep bottom bar lightweight so content stays front and center.”",
            quoteBy: "Priya · 15:12",
            summary: "Reviewed iOS native navigation patterns and gesture transitions.",
            decisions: ["Use standard NavigationStack transitions across detail screens."],
            openQuestions: [],
            actionItems: [
                ActionItem(
                    id: "a13",
                    text: "Audit tab/navigation bar contrast in light mode",
                    owner: "Priya Nair",
                    assignedBy: "Aarav Sharma",
                    done: true,
                    important: false
                )
            ]
        )
    ]

    var changes: [ChangeItem] = [
        ChangeItem(text: "Checkout moved from 2-step cart to single-page flow with Apple Pay", time: "Yesterday", meetingId: "m1"),
        ChangeItem(text: "ESOP pool expanded from 10% to 12.5% ahead of term sheet", time: "2d ago", meetingId: "m3")
    ]

    var assignedToMeItems: [ActionItemEntry] {
        openActionItems.filter { $0.item.owner == profile.name }
    }

    var assignedByMeItems: [ActionItemEntry] {
        openActionItems.filter { $0.item.owner != profile.name }
    }

    var scheduled: [ScheduledMeeting] = [
        ScheduledMeeting(
            id: "s1",
            title: "Frontend Staging Walkthrough",
            agenda: "Verify UPI retry UX on mobile Safari\nReview sticky header spacing on small screens\nSign off checkout token freeze",
            venue: "Studio Room 3B · HQ",
            domain: "Product & Design",
            dateKey: MeetreeStore.todayKey,
            time: "3:30 PM",
            durationMinutes: 60,
            organizer: "Priya Nair",
            threadId: "t1",
            participants: ["Priya Nair", "Rohan Verma"]
        ),
        ScheduledMeeting(
            id: "s2",
            title: "Partner Dry Run — Metrics",
            agenda: "Walk through 18-month retention cohorts\nConfirm ESOP pool cap-table impact",
            venue: "Executive Suite 2",
            domain: "Finance & Legal",
            dateKey: MeetreeStore.offsetDayKey(1),
            time: "6:00 PM",
            durationMinutes: 45,
            organizer: "Aarav Sharma",
            threadId: "t2",
            participants: ["Kabir Malhotra", "Neha Joshi"]
        ),
        ScheduledMeeting(
            id: "s3",
            title: "Staff Candidate Offer Review",
            agenda: "Finalize engineering comp band\nAlign on team placement",
            venue: "Boardroom 2",
            domain: "Hiring",
            dateKey: MeetreeStore.offsetDayKey(2),
            time: "11:00 AM",
            durationMinutes: 30,
            organizer: "Rohan Verma",
            threadId: "t3",
            participants: ["Rohan Verma"]
        ),
        ScheduledMeeting(
            id: "s4",
            title: "Q4 Design Token Sync",
            agenda: "Audit spacing & typography scale\nVerify coral/lilac surface tokens",
            venue: "Design Bay · Floor 3",
            domain: "Product & Design",
            dateKey: MeetreeStore.offsetDayKey(3),
            time: "2:00 PM",
            durationMinutes: 90,
            organizer: "Priya Nair",
            threadId: "t1",
            participants: ["Aarav Sharma", "Priya Nair"]
        )
    ]

    var chat: [ChatMessage] = [
        ChatMessage(
            isUser: false,
            text: "Hi Aarav! I’m Meetree Bot. Ask anything about your meetings, send summaries, or ask me to delete/update an item."
        )
    ]

    var chatHistory: [ChatSession] = [
        ChatSession(
            title: "Website Revamp decisions",
            timestamp: "Yesterday",
            messages: [
                ChatMessage(isUser: false, text: "Hi Aarav! I’m Meetree Bot. Ask anything about your meetings, send summaries, or ask me to delete/update an item."),
                ChatMessage(isUser: true, text: "What was decided in Website Revamp?"),
                ChatMessage(isUser: false, text: "From “Frontend Staging Walkthrough” (Today · 3:30 PM): Checkout flow staging build verified with Priya and Rohan. Key decision: Ship new checkout banner behind 10% feature flag on Friday.")
            ]
        ),
        ChatSession(
            title: "Series A Diligence recap",
            timestamp: "2d ago",
            messages: [
                ChatMessage(isUser: false, text: "Hi Aarav! I’m Meetree Bot. Ask anything about your meetings, send summaries, or ask me to delete/update an item."),
                ChatMessage(isUser: true, text: "Summarize Series A Diligence"),
                ChatMessage(isUser: false, text: "From “Investor Metrics Prep”: Net retention sheet reconciled for Q3 cohort; Neha is uploading the updated sheet ahead of Friday's partner sync.")
            ]
        ),
        ChatSession(
            title: "Q4 Hiring Loop feedback",
            timestamp: "4d ago",
            messages: [
                ChatMessage(isUser: false, text: "Hi Aarav! I’m Meetree Bot. Ask anything about your meetings, send summaries, or ask me to delete/update an item."),
                ChatMessage(isUser: true, text: "Who is advancing in Q4 Hiring Loop?"),
                ChatMessage(isUser: false, text: "Key decision: Advance both candidates to founder culture & comp sync.")
            ]
        )
    ]

    var isRecording: Bool = false
    var isRecordingPaused: Bool = false
    var recordingSeconds: Int = 0
    var recordingTitle: String = ""
    var recordingAgenda: String = ""
    var recordingVenue: String = ""
    var recordingDomain: String = "General"
    var recordingThreadId: String? = "t1"
    var recordingParticipants: [String]? = nil
    var recordingBookmarks: [String] = []

    @ObservationIgnored private var timerTask: Task<Void, Never>?
    @ObservationIgnored private var toastTask: Task<Void, Never>?

    static let domains = [
        "General",
        "Product & Design",
        "Engineering",
        "Finance & Legal",
        "Hiring",
        "Sales & Marketing"
    ]

    static let owners = [
        "Aarav Sharma",
        "Priya Nair",
        "Rohan Verma",
        "Kabir Malhotra",
        "Neha Joshi"
    ]

    var contacts: [ParticipantContact] = [
        ParticipantContact(id: "c1", name: "Priya Nair", phone: "+91 98201 11204", email: "priya.nair@icloud.com"),
        ParticipantContact(id: "c2", name: "Rohan Verma", phone: "+91 98112 33490", email: "rohan.verma@gmail.com"),
        ParticipantContact(id: "c3", name: "Kabir Malhotra", phone: "+91 99001 55821", email: "kabir.m@icloud.com"),
        ParticipantContact(id: "c4", name: "Neha Joshi", phone: "+91 97654 22109", email: "neha.joshi@gmail.com"),
        ParticipantContact(id: "c5", name: "Ananya Sen", phone: "+91 98201 44210", email: "ananya.sen@icloud.com"),
        ParticipantContact(id: "c6", name: "Vikram Patel", phone: "+91 98112 78430", email: "vikram.patel@gmail.com")
    ]

    static func keyOf(year: Int, month: Int, day: Int) -> String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    static var todayKey: String {
        let comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return keyOf(year: comps.year ?? 2026, month: comps.month ?? 1, day: comps.day ?? 1)
    }

    static func offsetDayKey(_ offset: Int) -> String {
        let cal = Calendar.current
        let now = Date()
        let range = cal.range(of: .day, in: .month, for: now) ?? 1..<29
        let comps = cal.dateComponents([.year, .month, .day], from: now)
        let targetDay = min(max(1, (comps.day ?? 1) + offset), range.upperBound - 1)
        return keyOf(year: comps.year ?? 2026, month: comps.month ?? 1, day: targetDay)
    }

    struct ActionItemEntry: Identifiable {
        let item: ActionItem
        let meetingId: String
        let meetingTitle: String
        var id: String { item.id }
    }

    var openActionItems: [ActionItemEntry] {
        meetings.flatMap { m in
            m.actionItems
                .filter { !$0.done }
                .map { ActionItemEntry(item: $0, meetingId: m.id, meetingTitle: m.title) }
        }
    }

    var activeThreads: [MeetingThread] {
        threads.filter { t in
            meetings.filter { $0.threadId == t.id }.count >= 2
        }
    }

    var standaloneMeetings: [Meeting] {
        let activeIds = Set(activeThreads.map(\.id))
        return meetings.filter { m in
            guard let tid = m.threadId else { return true }
            return !activeIds.contains(tid)
        }
    }

    func thread(for id: String?) -> MeetingThread? {
        guard let id else { return nil }
        return threads.first { $0.id == id }
    }

    func meeting(for id: String) -> Meeting? {
        meetings.first { $0.id == id }
    }

    func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    func showToast(_ message: String) {
        withAnimation(EaseTokens.springAnimation) {
            toastMessage = message
        }
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(for: .seconds(2.1))
            if !Task.isCancelled {
                withAnimation(EaseTokens.springAnimation) {
                    toastMessage = nil
                }
            }
        }
    }

    func completeOnboarding() {
        showOnboarding = false
        hapticTrigger += 1
    }

    func push(_ route: MeetreeRoute) {
        isAskBarCollapsed = false
        path.append(route)
    }

    func popToMeetings() {
        if let idx = path.lastIndex(of: .threads) {
            path = Array(path.prefix(idx + 1))
        } else {
            path = [.threads]
        }
        hapticTrigger += 1
    }

    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func toggleActionItem(id: String) {
        for idx in meetings.indices {
            if let aIdx = meetings[idx].actionItems.firstIndex(where: { $0.id == id }) {
                meetings[idx].actionItems[aIdx].done.toggle()
                if meetings[idx].actionItems[aIdx].done {
                    meetings[idx].actionItems[aIdx].inProgress = false
                }
                hapticTrigger += 1
                showToast(meetings[idx].actionItems[aIdx].done ? "Completed" : "Reopened")
                break
            }
        }
    }

    func setActionItemStatus(id: String, status: ActionItemStatus) {
        for idx in meetings.indices {
            if let aIdx = meetings[idx].actionItems.firstIndex(where: { $0.id == id }) {
                switch status {
                case .pending:
                    meetings[idx].actionItems[aIdx].done = false
                    meetings[idx].actionItems[aIdx].inProgress = false
                case .inProgress:
                    meetings[idx].actionItems[aIdx].done = false
                    meetings[idx].actionItems[aIdx].inProgress = true
                case .completed:
                    meetings[idx].actionItems[aIdx].done = true
                    meetings[idx].actionItems[aIdx].inProgress = false
                }
                hapticTrigger += 1
                showToast("Status: \(status.rawValue)")
                break
            }
        }
    }

    func nudgeOwner(_ owner: String) {
        let firstName = owner.split(separator: " ").first.map(String.init) ?? owner
        hapticTrigger += 1
        showToast("Nudged \(firstName) about due task")
    }

    func reassignActionItem(meetingId: String, actionId: String, owner: String) {
        guard let mIdx = meetings.firstIndex(where: { $0.id == meetingId }),
              let aIdx = meetings[mIdx].actionItems.firstIndex(where: { $0.id == actionId }) else {
            return
        }
        meetings[mIdx].actionItems[aIdx].owner = owner
        hapticTrigger += 1
        showToast("Reassigned to \(owner)")
    }

    func addActionItem(
        meetingId: String,
        text: String,
        owner: String,
        assignedBy: String? = nil,
        dueLabel: String?,
        important: Bool
    ) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let mIdx = meetings.firstIndex(where: { $0.id == meetingId }) else {
            return
        }
        let item = ActionItem(
            id: "a-\(UUID().uuidString.prefix(6))",
            text: trimmed,
            owner: owner,
            assignedBy: assignedBy ?? profile.name,
            dueLabel: dueLabel,
            done: false,
            important: important
        )
        meetings[mIdx].actionItems.insert(item, at: 0)
        hapticTrigger += 1
        showToast("Task added")
    }

    func updateActionItem(
        meetingId: String,
        actionId: String,
        text: String,
        owner: String,
        dueLabel: String?,
        important: Bool
    ) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let mIdx = meetings.firstIndex(where: { $0.id == meetingId }),
              let aIdx = meetings[mIdx].actionItems.firstIndex(where: { $0.id == actionId }) else {
            return
        }
        meetings[mIdx].actionItems[aIdx].text = trimmed
        meetings[mIdx].actionItems[aIdx].owner = owner
        meetings[mIdx].actionItems[aIdx].dueLabel = dueLabel
        meetings[mIdx].actionItems[aIdx].important = important
        hapticTrigger += 1
        showToast("Task updated")
    }

    func deleteActionItem(meetingId: String, actionId: String) {
        guard let mIdx = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        meetings[mIdx].actionItems.removeAll { $0.id == actionId }
        hapticTrigger += 1
        showToast("Task removed")
    }

    func addComment(to actionId: String, in meetingId: String, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let mIdx = meetings.firstIndex(where: { $0.id == meetingId }),
              let aIdx = meetings[mIdx].actionItems.firstIndex(where: { $0.id == actionId }) else {
            return
        }
        let comment = TaskComment(
            id: "cm-\(UUID().uuidString.prefix(6))",
            author: profile.name,
            text: trimmed,
            timestamp: "Just now"
        )
        meetings[mIdx].actionItems[aIdx].comments.append(comment)
        hapticTrigger += 1
        showToast("Comment added")
    }

    func markReviewed(meetingId: String) {
        guard let idx = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        meetings[idx].reviewed = true
        hapticTrigger += 1
        showToast("Marked as reviewed")
    }

    func addParticipant(_ name: String, to meetingId: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let idx = meetings.firstIndex(where: { $0.id == meetingId }),
              !meetings[idx].participants.contains(trimmed) else { return }
        meetings[idx].participants.append(trimmed)
        hapticTrigger += 1
        showToast("\(trimmed) added")
    }

    func removeParticipant(_ name: String, from meetingId: String) {
        guard let idx = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        meetings[idx].participants.removeAll { $0 == name }
        hapticTrigger += 1
        showToast("\(name) removed")
    }

    func setParticipants(_ names: [String], for meetingId: String) {
        guard let idx = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        meetings[idx].participants = names
    }

    func renameMeeting(id: String, title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let idx = meetings.firstIndex(where: { $0.id == id }) else { return }
        meetings[idx].title = trimmed
        hapticTrigger += 1
        showToast("Meeting renamed")
    }

    func applySpeakerLabels(
        meetingId: String,
        mapping: [String: String],
        fallbackLines: [TranscriptLine]
    ) {
        guard let mIdx = meetings.firstIndex(where: { $0.id == meetingId }) else { return }
        if meetings[mIdx].transcript.isEmpty {
            meetings[mIdx].transcript = fallbackLines
        }
        meetings[mIdx].transcript = meetings[mIdx].transcript.map { line in
            let updatedSpeaker = mapping[line.speaker] ?? line.speaker
            return TranscriptLine(
                id: line.id,
                timestamp: line.timestamp,
                speaker: updatedSpeaker,
                text: line.text
            )
        }
        meetings[mIdx].speakersLabeled = true
        hapticTrigger += 1
        showToast("Speakers labeled")
    }

    func updateTranscriptSpeaker(
        meetingId: String,
        lineId: String,
        newSpeaker: String,
        fallbackLines: [TranscriptLine]
    ) {
        let trimmed = newSpeaker.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let mIdx = meetings.firstIndex(where: { $0.id == meetingId }) else { return }

        if meetings[mIdx].transcript.isEmpty {
            meetings[mIdx].transcript = fallbackLines
        }
        guard let lIdx = meetings[mIdx].transcript.firstIndex(where: { $0.id == lineId }) else { return }
        let old = meetings[mIdx].transcript[lIdx]
        meetings[mIdx].transcript[lIdx] = TranscriptLine(
            id: old.id,
            timestamp: old.timestamp,
            speaker: trimmed,
            text: old.text
        )
        hapticTrigger += 1
        showToast("Speaker updated to \(trimmed)")
    }

    func sendBotQuery(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        chat.append(ChatMessage(isUser: true, text: trimmed))
        let low = trimmed.lowercased()
        let reply: String
        if low.contains("delete") || low.contains("remove") {
            reply = "I found \(meetings.count) meetings. Tell me the exact meeting title or action item you want to delete and I’ll remove it safely."
        } else if low.contains("send") || low.contains("share") {
            reply = "Ready to send! I can share the latest MoM for “\(meetings.first?.title ?? "Latest Meeting")” with Priya Nair & Rohan Verma. Tap confirm when ready."
        } else if low.contains("action") || low.contains("task") {
            let items = openActionItems
            let bullets = items.map { "• \($0.item.text) (\($0.item.owner))" }.joined(separator: "\n")
            reply = "You have \(items.count) open action items:\n\(bullets)"
        } else {
            let m = meetings.first {
                let firstWord = $0.title.lowercased().split(separator: " ").first.map(String.init) ?? ""
                return !firstWord.isEmpty && low.contains(firstWord)
            } ?? meetings[0]
            reply = "From “\(m.title)” (\(m.date)): \(m.summary) Key decision: \(m.decisions.first ?? "No major decision logged.")"
        }
        chat.append(ChatMessage(isUser: false, text: reply))
        hapticTrigger += 1
    }

    func startNewChat() {
        if let firstUser = chat.first(where: \.isUser) {
            let session = ChatSession(
                title: String(firstUser.text.prefix(40)),
                timestamp: "Just now",
                messages: chat
            )
            chatHistory.insert(session, at: 0)
        }
        if let greeting = chat.first {
            chat = [greeting]
        }
    }

    func loadChatSession(_ session: ChatSession) {
        chat = session.messages
    }

    func deleteChatSession(id: UUID) {
        chatHistory.removeAll { $0.id == id }
    }

    func clearChat() {
        if let first = chat.first {
            chat = [first]
        }
        chatHistory.removeAll()
    }

    func startRecording(
        title: String,
        agenda: String = "",
        venue: String = "",
        domain: String = "General",
        threadId: String? = "t1",
        participants: [String]? = nil
    ) {
        recordingTitle = title.isEmpty ? "Live Session" : title
        recordingAgenda = agenda.trimmingCharacters(in: .whitespacesAndNewlines)
        recordingVenue = venue.trimmingCharacters(in: .whitespacesAndNewlines)
        recordingDomain = domain.isEmpty ? "General" : domain
        recordingThreadId = threadId
        recordingParticipants = participants
        recordingSeconds = 0
        recordingBookmarks = []
        isRecordingPaused = false
        isRecording = true
        hapticTrigger += 1
        timerTask?.cancel()
        timerTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                if !Task.isCancelled && isRecording && !isRecordingPaused {
                    recordingSeconds += 1
                }
            }
        }
        push(.recording)
    }

    func addRecordingBookmark() {
        let stamp = formatTime(recordingSeconds)
        recordingBookmarks.insert("Key moment bookmarked at \(stamp)", at: 0)
        hapticTrigger += 1
        showToast("Bookmarked \(stamp)")
    }

    func startScheduled(_ scheduledId: String) {
        guard let item = scheduled.first(where: { $0.id == scheduledId }) else { return }
        startRecording(
            title: item.title,
            agenda: item.agenda,
            venue: item.venue,
            domain: item.domain,
            threadId: item.threadId,
            participants: item.participants
        )
    }

    func openScheduledMeetingPage(_ scheduledId: String) {
        guard let item = scheduled.first(where: { $0.id == scheduledId }) else { return }
        if let existingIdx = meetings.firstIndex(where: { $0.title == item.title }) {
            meetings[existingIdx].date = "Today, \(item.time)"
            meetings[existingIdx].agenda = item.agenda
            meetings[existingIdx].venue = item.venue
            meetings[existingIdx].domain = item.domain
            let syncedParticipants = [profile.name] + item.participants.filter { $0 != profile.name }
            if !syncedParticipants.isEmpty {
                meetings[existingIdx].participants = syncedParticipants
            }
            push(.minutes(meetingId: meetings[existingIdx].id))
            return
        }
        let newId = "m-sched-\(item.id)"
        let created = Meeting(
            id: newId,
            title: item.title,
            agenda: item.agenda,
            venue: item.venue,
            domain: item.domain,
            date: "Today, \(item.time)",
            duration: "\(item.durationMinutes)m",
            threadId: item.threadId,
            reviewed: false,
            participants: [profile.name] + item.participants.filter { $0 != profile.name },
            quote: "“Agenda & key discussion points will populate here once the session is recorded.”",
            quoteBy: item.organizer,
            summary: item.agenda.isEmpty
                ? "Scheduled session “\(item.title)” at \(item.time) (\(item.durationMinutes) min), organized by \(item.organizer)."
                : "Scheduled \(item.domain) session “\(item.title)” at \(item.time) (\(item.durationMinutes) min). Agenda: \(item.agenda)",
            decisions: [],
            openQuestions: [],
            actionItems: []
        )
        meetings.insert(created, at: 0)
        push(.minutes(meetingId: newId))
    }

    func stopRecording() {
        guard isRecording else { return }
        let recordedSeconds = max(recordingSeconds, 12)
        let title = recordingTitle
        let agenda = recordingAgenda
        let venue = recordingVenue
        let domain = recordingDomain
        let threadId = recordingThreadId
        let customParticipants = recordingParticipants
        timerTask?.cancel()
        isRecording = false
        isRecordingPaused = false
        recordingSeconds = 0
        recordingAgenda = ""
        recordingVenue = ""
        recordingDomain = "General"
        recordingThreadId = "t1"
        recordingParticipants = nil
        hapticTrigger += 1

        let mins = max(1, recordedSeconds / 60)
        let newId = "m-\(UUID().uuidString.prefix(6))"
        let isInstantRecord = (title == "Instant Recording" || title == "Live Session") && customParticipants == nil
        let resolvedParticipants = customParticipants ?? (isInstantRecord ? [] : [profile.name, "Priya Nair"])
        let generatedSummary = agenda.isEmpty
            ? "Captured live session “\(title)”. Discussed immediate priorities, aligned on next steps, and logged follow-up ownership."
            : "Captured live \(domain) session “\(title)” covering: \(agenda). Aligned on next steps and logged follow-up ownership."
        let newMeeting = Meeting(
            id: newId,
            title: title,
            agenda: agenda,
            venue: venue,
            domain: domain,
            date: "Just now",
            duration: "\(mins)m",
            threadId: threadId,
            reviewed: false,
            speakersLabeled: customParticipants != nil,
            participants: resolvedParticipants,
            quote: "“Let's ship the clean iOS flow first and validate with the team tomorrow.”",
            quoteBy: "\(profile.name.split(separator: " ").first.map(String.init) ?? "Aarav") · \(formatTime(recordedSeconds))",
            summary: generatedSummary,
            decisions: [
                "Proceed with the streamlined iOS flow for this week's release."
            ],
            openQuestions: [
                "Confirm final QA sign-off window before TestFlight build."
            ],
            actionItems: [
                ActionItem(
                    id: "a-\(UUID().uuidString.prefix(6))",
                    text: "Review generated minutes and share with attendees",
                    owner: profile.name,
                    assignedBy: "Priya Nair",
                    done: false,
                    important: false
                )
            ],
            transcript: [
                TranscriptLine(id: UUID().uuidString, timestamp: "00:08", speaker: "Speaker 1", text: "Thanks for joining. Let's keep this sync focused on what needs to ship next."),
                TranscriptLine(id: UUID().uuidString, timestamp: "00:24", speaker: "Speaker 2", text: "Everything is aligned on the UI side. Once we review the summary, I'll share it with the team."),
                TranscriptLine(id: UUID().uuidString, timestamp: formatTime(recordedSeconds), speaker: "Speaker 1", text: "Let's ship the clean iOS flow first and validate with the team tomorrow.")
            ]
        )
        meetings.insert(newMeeting, at: 0)

        if path.last == .recording {
            path[path.count - 1] = .analyzing(meetingId: newId)
        } else {
            push(.analyzing(meetingId: newId))
        }
    }

    func addContact(name: String, phone: String, email: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        contacts.append(
            ParticipantContact(
                id: "c-\(UUID().uuidString.prefix(6))",
                name: trimmedName,
                phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
                email: email.trimmingCharacters(in: .whitespacesAndNewlines)
            )
        )
        hapticTrigger += 1
        showToast("Saved \(trimmedName) to Contacts")
    }

    func deleteContact(id: String) {
        contacts.removeAll { $0.id == id }
        hapticTrigger += 1
    }

    func deleteMeeting(id: String) {
        let title = meetings.first(where: { $0.id == id })?.title ?? "Meeting"
        meetings.removeAll { $0.id == id }
        changes.removeAll { $0.meetingId == id }
        hapticTrigger += 1
        showToast("Deleted “\(title)”")
    }

    func deleteThread(id: String) {
        let name = threads.first(where: { $0.id == id })?.name ?? "Group"
        let removedIds = Set(meetings.filter { $0.threadId == id }.map(\.id))
        meetings.removeAll { $0.threadId == id }
        threads.removeAll { $0.id == id }
        changes.removeAll { removedIds.contains($0.meetingId) }
        hapticTrigger += 1
        showToast("Deleted “\(name)”")
    }

    func addScheduledMeeting(
        title: String,
        agenda: String = "",
        venue: String = "",
        domain: String = "General",
        dateKey: String? = nil,
        time: String,
        durationMinutes: Int = 60,
        threadId: String?,
        participants: [String] = ["Priya Nair", "Aarav Sharma"]
    ) {
        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Planned Meeting" : title
        scheduled.append(
            ScheduledMeeting(
                id: "s-\(UUID().uuidString.prefix(6))",
                title: finalTitle,
                agenda: agenda.trimmingCharacters(in: .whitespacesAndNewlines),
                venue: venue.trimmingCharacters(in: .whitespacesAndNewlines),
                domain: domain.isEmpty ? "General" : domain,
                dateKey: dateKey ?? selectedDateKey,
                time: time,
                durationMinutes: durationMinutes,
                organizer: profile.name,
                threadId: threadId,
                participants: participants
            )
        )
        activeSheet = nil
        hapticTrigger += 1
        showToast("Planned “\(finalTitle)”")
    }

    func rescheduleMeeting(
        id: String,
        title: String,
        agenda: String? = nil,
        venue: String? = nil,
        domain: String? = nil,
        dateKey: String,
        time: String,
        durationMinutes: Int,
        threadId: String?,
        participants: [String]
    ) {
        guard let idx = scheduled.firstIndex(where: { $0.id == id }) else { return }
        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? scheduled[idx].title : title
        scheduled[idx].title = finalTitle
        if let agenda {
            scheduled[idx].agenda = agenda.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let venue {
            scheduled[idx].venue = venue.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let domain {
            scheduled[idx].domain = domain.isEmpty ? "General" : domain
        }
        scheduled[idx].dateKey = dateKey
        scheduled[idx].time = time
        scheduled[idx].durationMinutes = durationMinutes
        scheduled[idx].threadId = threadId
        scheduled[idx].participants = participants
        activeSheet = nil
        hapticTrigger += 1
        showToast("Updated “\(finalTitle)”")
    }
}
