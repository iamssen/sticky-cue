import Foundation

extension Note {
    /// 그 날짜에 반복이 걸리는지(시각은 보지 않음). 그 달에 없는 날짜(예: 11월 31일)는 걸리지 않습니다.
    func occurs(onDayOf date: Date, calendar: Calendar) -> Bool {
        switch repeatRule {
        case .daily:
            return true
        case .weekly:
            return weekdays.contains(calendar.component(.weekday, from: date))
        case .monthly:
            let day = calendar.component(.day, from: date)
            if monthDay == Note.lastDayOfMonth {
                return day == calendar.range(of: .day, in: .month, for: date)?.count
            }
            return day == monthDay
        }
    }

    /// 그 시각에 위젯에 보여야 하는지
    func isActive(at date: Date, calendar: Calendar) -> Bool {
        if allDay { return occurs(onDayOf: date, calendar: calendar) }
        let minute = minuteOfDay(date, calendar: calendar)
        if start < end {
            return occurs(onDayOf: date, calendar: calendar) && minute >= start && minute < end
        }
        // 자정을 넘는 시간대: 자정 이후 부분은 전날의 반복에 속합니다.
        if minute >= start && occurs(onDayOf: date, calendar: calendar) { return true }
        if minute < end, let yesterday = calendar.date(byAdding: .day, value: -1, to: date) {
            return occurs(onDayOf: yesterday, calendar: calendar)
        }
        return false
    }

    /// 편집 앱 카드 위에 보이는 상태
    func status(at date: Date, calendar: Calendar) -> NoteStatus {
        if repeatRule == .weekly && weekdays.isEmpty { return .needsWeekday }
        if isActive(at: date, calendar: calendar) { return .showing }
        guard occurs(onDayOf: date, calendar: calendar) else { return .resting }
        if !allDay && start > minuteOfDay(date, calendar: calendar) { return .later(start) }
        return .finished
    }
}

enum NoteStatus: Equatable {
    case showing
    case later(Int)
    case resting
    case finished
    case needsWeekday

    var text: String {
        switch self {
        case .showing: "지금 표시 중"
        case .later(let minute): "오늘 \(formatMinute(minute))부터"
        case .resting: "오늘은 쉼"
        case .finished: "오늘은 끝남"
        case .needsWeekday: "요일을 고르세요"
        }
    }

    /// SF Symbol 이름
    var symbol: String {
        switch self {
        case .showing: "eye"
        case .later: "clock"
        case .resting: "moon"
        case .finished: "checkmark.circle"
        case .needsWeekday: "exclamationmark.triangle"
        }
    }
}

func minuteOfDay(_ date: Date, calendar: Calendar) -> Int {
    let parts = calendar.dateComponents([.hour, .minute], from: date)
    return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
}

func formatMinute(_ minute: Int) -> String {
    String(format: "%02d:%02d", minute / 60 % 24, minute % 60)
}

/// 위젯 timeline의 한 칸: 그 시각부터 보일 포스트잇(없으면 nil)
struct NoteSlot: Equatable {
    var date: Date
    var note: Note?
}

enum Rotation {
    /// 겹친 포스트잇이 바뀌는 간격(초)
    static let interval: TimeInterval = 5 * 60

    /// 그 시각에 보일 포스트잇. 겹치면 시계 기준 5분 칸마다 목록 순서대로 돌아갑니다.
    /// 칸 번호를 시각에서 구하므로, timeline을 언제 다시 만들어도 같은 시각에는 같은 포스트잇이 나옵니다.
    static func note(at date: Date, in notes: [Note], calendar: Calendar) -> Note? {
        let active = notes.filter { $0.isActive(at: date, calendar: calendar) }
        guard !active.isEmpty else { return nil }
        let slot = Int(floor(date.timeIntervalSince1970 / interval))
        return active[((slot % active.count) + active.count) % active.count]
    }

    /// now부터 hours시간 동안의 timeline. 5분 칸마다 계산하고, 같은 포스트잇이 이어지는 칸은 합칩니다.
    /// 마지막 칸은 끝 시각이라 그때 위젯이 timeline을 다시 만듭니다.
    static func slots(from now: Date, hours: Int, notes: [Note], calendar: Calendar) -> [NoteSlot] {
        var result = [NoteSlot(date: now, note: note(at: now, in: notes, calendar: calendar))]
        let first = (floor(now.timeIntervalSince1970 / interval) + 1) * interval
        let horizon = now.addingTimeInterval(TimeInterval(hours) * 3600)
        var time = Date(timeIntervalSince1970: first)
        while time < horizon {
            let current = note(at: time, in: notes, calendar: calendar)
            if current != result[result.count - 1].note {
                result.append(NoteSlot(date: time, note: current))
            }
            time = time.addingTimeInterval(interval)
        }
        result.append(NoteSlot(date: horizon, note: note(at: horizon, in: notes, calendar: calendar)))
        return result
    }
}
