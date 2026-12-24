import SwiftUI

@main
struct MeetreeIOSApp: App {
    @State private var store = MeetreeStore()

    var body: some Scene {
        WindowGroup {
            ZStack(alignment: .top) {
                if store.showOnboarding {
                    OnboardingView()
                        .transition(.opacity)
                } else {
                    NavigationStack(path: $store.path) {
                        BriefingScreen()
                            .navigationDestination(for: MeetreeRoute.self) { route in
                                switch route {
                                case .calendar:
                                    CalendarScreen()
                                case .threads:
                                    ThreadsScreen()
                                case let .threadDetail(threadId):
                                    ThreadDetailScreen(threadId: threadId)
                                case let .threadInsights(threadId):
                                    ThreadInsightsScreen(threadId: threadId)
                                case let .minutes(meetingId):
                                    MinutesScreen(meetingId: meetingId)
                                case let .actionItems(meetingId):
                                    ActionItemsScreen(meetingId: meetingId)
                                case let .taskDetail(meetingId, actionId):
                                    TaskDetailScreen(meetingId: meetingId, actionId: actionId)
                                case .chat:
                                    ChatScreen()
                                case .profile:
                                    ProfileScreen()
                                case .settings:
                                    SettingsScreen()
                                case .shortcuts:
                                    ShortcutsScreen()
                                case .watch:
                                    WatchScreen()
                                case .recording:
                                    RecordingScreen()
                                case let .analyzing(meetingId):
                                    AnalyzingScreen(meetingId: meetingId)
                                }
                            }
                    }
                    .transition(.opacity)
                }

                // Global Liquid Glass Ask Bar across main screens (hidden on Profile, Watch, Recording, Analyzing, Chat, Minutes)
                if store.shouldShowGlobalAskBar {
                    VStack {
                        Spacer()
                        AskBarView(
                            text: $store.askBarText,
                            isCollapsed: store.isAskBarCollapsed,
                            onExpand: {
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                                    store.isAskBarCollapsed = false
                                }
                            },
                            onSend: { rawQuery in
                                let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
                                store.askBarText = ""
                                if !query.isEmpty {
                                    store.sendBotQuery(query)
                                }
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
                                    store.push(.chat)
                                }
                            }
                        )
                        .padding(.horizontal, 16)
                        .padding(.bottom, 8)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(700)
                }

                // Live Recording Mini-Pill (Liquid Glass)
                if store.isRecording && store.path.last != .recording {
                    Button {
                        store.push(.recording)
                    } label: {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color(hex: 0xEF4444))
                                .frame(width: 8, height: 8)
                            Text(store.formatTime(store.recordingSeconds))
                                .font(.footnote.weight(.semibold).monospacedDigit())
                                .foregroundStyle(.white)
                            Text("Live")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(EaseTokens.ink)
                        .clipShape(Capsule())
                        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 4)
                    }
                    .padding(.top, 6)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                // Toast Banner
                if let toast = store.toastMessage {
                    Text(toast)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(EaseTokens.ink)
                        .clipShape(Capsule())
                        .shadow(color: Color(hex: 0x111111, alpha: 0.14), radius: 16, x: 0, y: 8)
                        .padding(.top, 10)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .zIndex(900)
                }
            }
            .environment(store)
            .tint(EaseTokens.ink)
            .preferredColorScheme(.light)
            .sensoryFeedback(.impact(flexibility: .soft), trigger: store.hapticTrigger)
            .sheet(item: $store.activeSheet) { sheet in
                switch sheet {
                case .newMeeting:
                    NewMeetingSheetView()
                        .environment(store)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                        .presentationCornerRadius(50)
                case .importMedia:
                    ImportMediaSheetView()
                        .environment(store)
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                case .allActionItems:
                    AllActionItemsSheetView()
                        .environment(store)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                case .quickSchedule:
                    QuickScheduleSheetView()
                        .environment(store)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                        .presentationCornerRadius(50)
                }
            }
        }
    }
}
