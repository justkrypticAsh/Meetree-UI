import Foundation

enum ThreadTone: String, Codable, Sendable {
    case coral
    case lilac
    case ink
}

enum PrivacyMode: String, CaseIterable, Identifiable, Sendable {
    case cloud = "Cloud-based"
    case onDevice = "On-device"

    var id: String { rawValue }
}

enum CalendarViewMode: String, CaseIterable, Identifiable, Sendable {
    case day = "Day"
    case week = "Week"
    case month = "Month"

    var id: String { rawValue }
}

struct ActionItem: Identifiable, Hashable, Sendable {
    let id: String
    var text: String
    var owner: String
    var assignedBy: String = "Aarav Sharma"
    var dueLabel: String? = nil
    var done: Bool
    var important: Bool
}

struct TranscriptLine: Identifiable, Hashable, Sendable {
    let id: String
    let timestamp: String
    let speaker: String
    let text: String
}

struct Meeting: Identifiable, Hashable, Sendable {
    let id: String
    var title: String
    var date: String
    var duration: String
    var threadId: String?
    var reviewed: Bool
    var speakersLabeled: Bool = true
    var participants: [String]
    var quote: String
    var quoteBy: String
    var summary: String
    var decisions: [String]
    var claims: [String] = []
    var prerequisites: [String] = []
    var openQuestions: [String]
    var actionItems: [ActionItem]
    var transcript: [TranscriptLine] = []
}

struct MeetingThread: Identifiable, Hashable, Sendable {
    let id: String
    var tone: ThreadTone
    var name: String
    var brief: String
    var lastDate: String
}

struct ChangeItem: Identifiable, Hashable, Sendable {
    let id = UUID()
    let text: String
    let time: String
    let meetingId: String
}

struct ScheduledMeeting: Identifiable, Hashable, Sendable {
    let id: String
    var title: String
    var dateKey: String
    var time: String
    var durationMinutes: Int = 60
    var organizer: String = "Aarav Sharma"
    var threadId: String?
    var participants: [String]
}

struct ParticipantContact: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var phone: String
    var email: String
}

struct ChatMessage: Identifiable, Hashable, Sendable {
    let id = UUID()
    let isUser: Bool
    let text: String
}

struct ChatSession: Identifiable, Hashable, Sendable {
    let id = UUID()
    let title: String
    let timestamp: String
    let messages: [ChatMessage]
}

struct ProfileInfo: Sendable {
    var name: String
    var initials: String
    var email: String = "aarav@meetree.ai"
    var role: String = "Product Lead"
    var plan: String
    var privacy: PrivacyMode
}

enum MeetreeRoute: Hashable {
    case calendar
    case threads
    case threadDetail(threadId: String)
    case threadInsights(threadId: String)
    case minutes(meetingId: String)
    case actionItems(meetingId: String?)
    case chat
    case profile
    case settings
    case shortcuts
    case watch
    case recording
    case analyzing(meetingId: String)
}

enum ActiveSheet: String, Identifiable {
    case newMeeting
    case importMedia
    case allActionItems
    case quickSchedule

    var id: String { rawValue }
}
