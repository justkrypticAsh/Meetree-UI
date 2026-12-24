import SwiftUI

private enum ScheduleViewMode: String, CaseIterable, Identifiable {
    case month = "Month"
    case day = "Day"

    var id: String { rawValue }
}

struct CalendarScreen: View {
    @Environment(MeetreeStore.self) private var store
    @State private var viewMode: ScheduleViewMode = .month

    private let timelineStartHour = 0
    private let timelineEndHour = 24
    private let dayHourHeight: CGFloat = 68

    private var gmtLabel: String {
        let seconds = TimeZone.current.secondsFromGMT()
        let sign = seconds >= 0 ? "+" : "-"
        let absSeconds = abs(seconds)
        let hours = absSeconds / 3600
        let mins = (absSeconds % 3600) / 60
        if mins == 0 {
            return "GMT\(sign)\(hours)"
        }
        return String(format: "GMT%@%d:%02d", sign, hours, mins)
    }

    private var calendar: Calendar { Calendar.current }

    private var selectedDateObj: Date {
        let parts = store.selectedDateKey.split(separator: "-").compactMap { Int($0) }
        if parts.count == 3,
           let date = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) {
            return date
        }
        return Date()
    }

    private var currentMonthTitle: String {
        selectedDateObj.formatted(.dateTime.month(.wide).year())
    }

    private var monthMeta: (year: Int, month: Int, firstWeekday: Int, daysInMonth: Int) {
        let comps = calendar.dateComponents([.year, .month], from: selectedDateObj)
        let year = comps.year ?? 2026
        let month = comps.month ?? 12
        let firstOfMonth = calendar.date(from: DateComponents(year: year, month: month, day: 1)) ?? selectedDateObj
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth) - 1
        let daysInMonth = calendar.range(of: .day, in: .month, for: selectedDateObj)?.count ?? 30
        return (year, month, firstWeekday, daysInMonth)
    }

    private var weekDates: [Date] {
        let weekday = calendar.component(.weekday, from: selectedDateObj) // 1 = Sun
        let startOfWeek = calendar.date(byAdding: .day, value: -(weekday - 1), to: selectedDateObj) ?? selectedDateObj
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: startOfWeek) }
    }

    private var selectedDayMeetings: [ScheduledMeeting] {
        meetings(for: store.selectedDateKey)
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Schedule View", selection: $viewMode.animation(EaseTokens.springAnimation)) {
                ForEach(ScheduleViewMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.top, 6)
            .padding(.bottom, 10)

            switch viewMode {
            case .month:
                monthView
            case .day:
                dayView
            }
        }
        .background(EaseTokens.surface.ignoresSafeArea())
        .navigationTitle(currentMonthTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.activeSheet = .quickSchedule
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Schedule meeting")
            }
        }
    }

    // MARK: - Month View

    private var monthView: some View {
        VStack(spacing: 0) {
            let meta = monthMeta
            let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"], id: \.self) { wd in
                    Text(wd)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(EaseTokens.inkSecondary)
                        .frame(height: 20)
                }

                ForEach(0..<meta.firstWeekday, id: \.self) { idx in
                    Color.clear.frame(height: 42).id("blank-\(idx)")
                }

                ForEach(1...meta.daysInMonth, id: \.self) { day in
                    let key = MeetreeStore.keyOf(year: meta.year, month: meta.month, day: day)
                    let isToday = key == MeetreeStore.todayKey
                    let isSelected = key == store.selectedDateKey
                    let dayMeetings = meetings(for: key)

                    Button {
                        withAnimation(EaseTokens.springAnimation) {
                            store.selectedDateKey = key
                        }
                    } label: {
                        VStack(spacing: 3) {
                            Text("\(day)")
                                .font(.subheadline.weight(isToday || isSelected ? .bold : .regular).monospacedDigit())
                                .foregroundStyle(
                                    isToday ? .white : (isSelected ? EaseTokens.coralDeep : EaseTokens.ink)
                                )
                                .frame(width: 34, height: 34)
                                .background(
                                    Circle()
                                        .fill(
                                            isToday
                                                ? EaseTokens.coral
                                                : (isSelected ? EaseTokens.coralSoft : .clear)
                                        )
                                )

                            HStack(spacing: 3) {
                                ForEach(Array(dayMeetings.prefix(3).enumerated()), id: \.offset) { _, meeting in
                                    Circle()
                                        .fill(accentColor(for: meeting))
                                        .frame(width: 4.5, height: 4.5)
                                }
                            }
                            .frame(height: 5)
                        }
                        .frame(height: 42)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)

            Divider()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .center) {
                        Text(selectedDateObj.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(EaseTokens.ink)

                        if store.selectedDateKey == MeetreeStore.todayKey {
                            Text("Today")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(EaseTokens.coralDeep)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(EaseTokens.coralSoft)
                                .clipShape(Capsule())
                        }

                        Spacer()

                        if !selectedDayMeetings.isEmpty {
                            Text("\(selectedDayMeetings.count) \(selectedDayMeetings.count == 1 ? "meeting" : "meetings")")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(EaseTokens.inkSecondary)
                        }
                    }
                    .frame(minHeight: 24)

                    if selectedDayMeetings.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .font(.title2)
                                .foregroundStyle(EaseTokens.inkTertiary)
                            Text("No meetings scheduled")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(EaseTokens.inkSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 36)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(selectedDayMeetings) { meeting in
                                monthMeetingRow(meeting)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 24)
            }
        }
    }

    private func monthMeetingRow(_ meeting: ScheduledMeeting) -> some View {
        let accent = accentColor(for: meeting)

        return Button {
            store.openScheduledMeetingPage(meeting.id)
        } label: {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(accent)
                    .frame(width: 4, height: 40)

                VStack(alignment: .leading, spacing: 3) {
                    Text(meeting.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(EaseTokens.ink)
                        .lineLimit(1)

                    HStack(spacing: 6) {
                        Text("\(meeting.durationMinutes) min")
                            .font(.caption.weight(.medium).monospacedDigit())
                            .foregroundStyle(accent)

                        Text("·")
                            .foregroundStyle(EaseTokens.inkTertiary)

                        Text(meeting.venue.isEmpty ? "Scheduled by \(meeting.organizer)" : meeting.venue)
                            .font(.caption)
                            .foregroundStyle(EaseTokens.inkSecondary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(EaseTokens.inkTertiary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(EaseTokens.bg)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(EaseTokens.border, lineWidth: 0.75)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Day View (Compact Strip + Hourly Duration Blocks)

    private var dayView: some View {
        VStack(spacing: 0) {
            // Compact "patli si patti" day switcher strip
            HStack(spacing: 4) {
                ForEach(weekDates, id: \.self) { date in
                    let key = dateKey(for: date)
                    let isToday = key == MeetreeStore.todayKey
                    let isSelected = key == store.selectedDateKey
                    let hasMeeting = !meetings(for: key).isEmpty

                    Button {
                        withAnimation(EaseTokens.springAnimation) {
                            store.selectedDateKey = key
                        }
                    } label: {
                        VStack(spacing: 2) {
                            Text(date.formatted(.dateTime.weekday(.narrow)))
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(isSelected ? EaseTokens.coralDeep : EaseTokens.inkSecondary)

                            Text("\(calendar.component(.day, from: date))")
                                .font(.caption.weight(isSelected || isToday ? .bold : .medium).monospacedDigit())
                                .foregroundStyle(
                                    isToday ? .white : (isSelected ? EaseTokens.coralDeep : EaseTokens.ink)
                                )
                                .frame(width: 26, height: 26)
                                .background(
                                    Circle()
                                        .fill(
                                            isToday
                                                ? EaseTokens.coral
                                                : (isSelected ? EaseTokens.coralSoft : .clear)
                                        )
                                )

                            Circle()
                                .fill(hasMeeting ? EaseTokens.coral : .clear)
                                .frame(width: 3.5, height: 3.5)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 6)

            Divider()

            HStack(spacing: 0) {
                Text(gmtLabel)
                    .font(.system(size: 10, weight: .semibold).monospacedDigit())
                    .foregroundStyle(EaseTokens.inkTertiary)
                    .frame(width: 56, alignment: .center)

                Text(selectedDateObj.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(EaseTokens.inkSecondary)
                    .padding(.leading, 6)

                Spacer()

                if store.selectedDateKey != MeetreeStore.todayKey {
                    Button("Today") {
                        withAnimation(EaseTokens.springAnimation) {
                            store.selectedDateKey = MeetreeStore.todayKey
                        }
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(EaseTokens.coralDeep)
                    .padding(.trailing, 16)
                }
            }
            .frame(minHeight: 28)
            .padding(.vertical, 5)
            .background(EaseTokens.bg.opacity(0.65))

            Divider()

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    GeometryReader { geo in
                        let gutterWidth: CGFloat = 56
                        let rightPadding: CGFloat = 14
                        let blockWidth = max(120, geo.size.width - gutterWidth - rightPadding - 6)

                        ZStack(alignment: .topLeading) {
                            VStack(spacing: 0) {
                                ForEach(timelineStartHour...timelineEndHour, id: \.self) { hour in
                                    HStack(spacing: 0) {
                                        Text(formatHour(hour))
                                            .font(.caption2.weight(.medium).monospacedDigit())
                                            .foregroundStyle(EaseTokens.inkTertiary)
                                            .frame(width: gutterWidth, alignment: .trailing)
                                            .padding(.trailing, 8)
                                            .offset(y: -dayHourHeight / 2 + 2)

                                        VStack(spacing: 0) {
                                            Divider()
                                            Spacer()
                                        }
                                        .frame(maxWidth: .infinity)
                                        .frame(height: dayHourHeight)
                                    }
                                    .id("hour-\(hour)")
                                }
                            }

                            // Current time indicator when viewing Today
                            if store.selectedDateKey == MeetreeStore.todayKey,
                               let nowY = currentTimeYOffset(hourHeight: dayHourHeight) {
                                HStack(spacing: 4) {
                                    Text(currentTime24h())
                                        .font(.system(size: 10, weight: .bold).monospacedDigit())
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2.5)
                                        .background(EaseTokens.coral)
                                        .clipShape(Capsule())
                                        .frame(width: gutterWidth - 4, alignment: .trailing)

                                    Circle()
                                        .fill(EaseTokens.coral)
                                        .frame(width: 7, height: 7)

                                    Rectangle()
                                        .fill(EaseTokens.coral)
                                        .frame(height: 1.5)
                                }
                                .padding(.trailing, rightPadding)
                                .offset(y: nowY - 9)
                            }

                            // Full-width duration-proportional meeting boxes
                            ForEach(selectedDayMeetings) { meeting in
                                let y = yOffset(for: meeting.time, hourHeight: dayHourHeight)
                                let h = blockHeight(durationMinutes: meeting.durationMinutes, hourHeight: dayHourHeight, minHeight: 38)
                                let accent = accentColor(for: meeting)
                                let soft = softColor(for: meeting)

                                Button {
                                    store.openScheduledMeetingPage(meeting.id)
                                } label: {
                                    HStack(spacing: 0) {
                                        RoundedRectangle(cornerRadius: 2, style: .continuous)
                                            .fill(accent)
                                            .frame(width: 3.5)
                                            .padding(.vertical, 6)
                                            .padding(.leading, 5)

                                        VStack(alignment: .leading, spacing: 3) {
                                            HStack(alignment: .firstTextBaseline) {
                                                Text(meeting.title)
                                                    .font(.subheadline.weight(.bold))
                                                    .foregroundStyle(EaseTokens.ink)
                                                    .lineLimit(1)

                                                Spacer(minLength: 6)

                                                Text("\(meeting.durationMinutes)m")
                                                    .font(.caption2.weight(.semibold).monospacedDigit())
                                                    .foregroundStyle(EaseTokens.inkSecondary)
                                                    .padding(.horizontal, 7)
                                                    .padding(.vertical, 2)
                                                    .background(.white.opacity(0.82))
                                                    .clipShape(Capsule())
                                            }

                                            Text(timeRangeLabel(for: meeting))
                                                .font(.caption.weight(.semibold).monospacedDigit())
                                                .foregroundStyle(accent)

                                            if h >= 68 {
                                                Text("Scheduled by \(meeting.organizer)")
                                                    .font(.caption2)
                                                    .foregroundStyle(EaseTokens.inkSecondary)
                                                    .lineLimit(1)
                                            }
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 8)
                                    }
                                    .frame(width: blockWidth, height: h, alignment: .topLeading)
                                    .background(soft.opacity(0.55))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(accent.opacity(0.16), lineWidth: 0.75)
                                    )
                                }
                                .buttonStyle(.plain)
                                .offset(x: gutterWidth + 6, y: y)
                            }
                        }
                    }
                    .frame(height: CGFloat(timelineEndHour - timelineStartHour + 1) * dayHourHeight + 24)
                    .padding(.top, 10)
                }
                .onAppear {
                    proxy.scrollTo("hour-8", anchor: .top)
                }
            }
        }
    }

    // MARK: - Helpers

    private func meetings(for key: String) -> [ScheduledMeeting] {
        store.scheduled
            .filter { $0.dateKey == key }
            .sorted { parseMinutesFromMidnight($0.time) < parseMinutesFromMidnight($1.time) }
    }

    private func dateKey(for date: Date) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        return MeetreeStore.keyOf(year: comps.year ?? 2026, month: comps.month ?? 12, day: comps.day ?? 1)
    }

    private func formatHour(_ hour: Int) -> String {
        String(format: "%02d:00", hour % 24)
    }

    private func currentTime24h() -> String {
        let comps = calendar.dateComponents([.hour, .minute], from: Date())
        return String(format: "%02d:%02d", comps.hour ?? 0, comps.minute ?? 0)
    }

    private func parseMinutesFromMidnight(_ time: String) -> Int {
        let trimmed = time.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let isPM = trimmed.hasSuffix("PM")
        let isAM = trimmed.hasSuffix("AM")
        let clean = trimmed
            .replacingOccurrences(of: "PM", with: "")
            .replacingOccurrences(of: "AM", with: "")
            .trimmingCharacters(in: .whitespaces)
        let parts = clean.split(separator: ":").compactMap { Int($0) }
        var hour = parts.first ?? 15
        let minute = parts.count > 1 ? parts[1] : 0
        if isPM && hour < 12 { hour += 12 }
        if isAM && hour == 12 { hour = 0 }
        return hour * 60 + minute
    }

    private func yOffset(for time: String, hourHeight: CGFloat) -> CGFloat {
        let totalMinutes = parseMinutesFromMidnight(time)
        let startMinutes = timelineStartHour * 60
        let deltaMinutes = max(0, totalMinutes - startMinutes)
        return CGFloat(deltaMinutes) / 60.0 * hourHeight
    }

    private func blockHeight(durationMinutes: Int, hourHeight: CGFloat, minHeight: CGFloat) -> CGFloat {
        max(minHeight, CGFloat(durationMinutes) / 60.0 * hourHeight)
    }

    private func currentTimeYOffset(hourHeight: CGFloat) -> CGFloat? {
        let comps = calendar.dateComponents([.hour, .minute], from: Date())
        let hour = comps.hour ?? 0
        let minute = comps.minute ?? 0
        guard hour >= timelineStartHour && hour <= timelineEndHour else { return nil }
        let deltaMinutes = (hour - timelineStartHour) * 60 + minute
        return CGFloat(deltaMinutes) / 60.0 * hourHeight
    }

    private func timeRangeLabel(for meeting: ScheduledMeeting) -> String {
        let startMins = parseMinutesFromMidnight(meeting.time)
        let endMins = startMins + meeting.durationMinutes
        return "\(meeting.time) – \(formatMinutes(endMins))"
    }

    private func formatMinutes(_ totalMinutes: Int) -> String {
        let normalized = ((totalMinutes % (24 * 60)) + (24 * 60)) % (24 * 60)
        let h24 = normalized / 60
        let m = normalized % 60
        let suffix = h24 >= 12 ? "PM" : "AM"
        let h12 = h24 % 12 == 0 ? 12 : h24 % 12
        return String(format: "%d:%02d %@", h12, m, suffix)
    }

    private func accentColor(for meeting: ScheduledMeeting) -> Color {
        EaseTokens.coralDeep
    }

    private func softColor(for meeting: ScheduledMeeting) -> Color {
        EaseTokens.coralSoft
    }
}
