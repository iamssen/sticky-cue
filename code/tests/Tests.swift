import Foundation

// 스케줄 계산·저장 형식·글자 맞춤 검사. code/test.sh로 실행합니다.

var failures = 0
var checks = 0

func expect(_ condition: Bool, _ message: String, line: Int = #line) {
    checks += 1
    if !condition {
        failures += 1
        print("실패 (\(line)행): \(message)")
    }
}

let calendar: Calendar = {
    var value = Calendar(identifier: .gregorian)
    value.timeZone = TimeZone(identifier: "Asia/Seoul")!
    return value
}()

func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

@main
struct Tests {
    static func main() {
        dailyRange()
        weekly()
        overnight()
        monthly()
        statuses()
        rotation()
        timeline()
        storage()
        textFit()
        print("검사 \(checks)개 중 실패 \(failures)개")
        exit(failures == 0 ? 0 : 1)
    }

    static func dailyRange() {
        let note = Note(repeatRule: .daily, allDay: false, start: 10 * 60, end: 18 * 60)
        expect(note.isActive(at: at(2026, 12, 17, 10, 12), calendar: calendar), "매일 10~18시는 10:12에 보입니다")
        expect(!note.isActive(at: at(2026, 12, 17, 9, 59), calendar: calendar), "시작 전에는 보이지 않습니다")
        expect(!note.isActive(at: at(2026, 12, 17, 18, 0), calendar: calendar), "끝 시각부터는 보이지 않습니다")
        let allDay = Note(repeatRule: .daily, allDay: true)
        expect(allDay.isActive(at: at(2026, 12, 17, 0, 0), calendar: calendar), "하루 종일은 자정에도 보입니다")
    }

    static func weekly() {
        let weekdays = Note(repeatRule: .weekly, weekdays: [2, 3, 4, 5, 6], allDay: true)
        expect(weekdays.isActive(at: at(2026, 12, 17, 12, 0), calendar: calendar), "평일 반복은 목요일에 보입니다")
        expect(!weekdays.isActive(at: at(2026, 12, 19, 12, 0), calendar: calendar), "평일 반복은 토요일에 보이지 않습니다")
        let none = Note(repeatRule: .weekly, weekdays: [], allDay: true)
        expect(!none.isActive(at: at(2026, 12, 17, 12, 0), calendar: calendar), "요일이 없으면 보이지 않습니다")
    }

    static func overnight() {
        let daily = Note(repeatRule: .daily, allDay: false, start: 22 * 60 + 30, end: 60)
        expect(daily.isOvernight, "22:30~01:00은 자정을 넘습니다")
        expect(daily.isActive(at: at(2026, 12, 17, 23, 0), calendar: calendar), "자정 전 부분에 보입니다")
        expect(daily.isActive(at: at(2026, 12, 18, 0, 30), calendar: calendar), "자정 뒤 부분에 보입니다")
        expect(!daily.isActive(at: at(2026, 12, 18, 1, 0), calendar: calendar), "끝 시각부터는 보이지 않습니다")
        // 금요일(weekday 6) 22:00~02:00
        let friday = Note(repeatRule: .weekly, weekdays: [6], allDay: false, start: 22 * 60, end: 2 * 60)
        expect(friday.isActive(at: at(2026, 12, 19, 1, 0), calendar: calendar), "토요일 01:00은 금요일 반복의 뒷부분입니다")
        expect(!friday.isActive(at: at(2026, 12, 18, 1, 0), calendar: calendar), "금요일 01:00은 목요일 반복이 없어 보이지 않습니다")
        expect(friday.isActive(at: at(2026, 12, 18, 23, 0), calendar: calendar), "금요일 23:00에 보입니다")
    }

    static func monthly() {
        let day25 = Note(repeatRule: .monthly, monthDay: 25, allDay: true)
        expect(day25.isActive(at: at(2026, 12, 25, 9, 0), calendar: calendar), "매월 25일은 25일에 보입니다")
        expect(!day25.isActive(at: at(2026, 12, 24, 9, 0), calendar: calendar), "매월 25일은 24일에 보이지 않습니다")
        let last = Note(repeatRule: .monthly, monthDay: Note.lastDayOfMonth, allDay: true)
        expect(last.isActive(at: at(2026, 2, 28, 9, 0), calendar: calendar), "말일은 2026년 2월 28일입니다")
        expect(!last.isActive(at: at(2026, 2, 27, 9, 0), calendar: calendar), "2월 27일은 말일이 아닙니다")
        expect(last.isActive(at: at(2026, 12, 31, 9, 0), calendar: calendar), "12월 말일은 31일입니다")
        let day31 = Note(repeatRule: .monthly, monthDay: 31, allDay: true)
        expect(!day31.isActive(at: at(2026, 11, 30, 9, 0), calendar: calendar), "31일 반복은 11월 30일로 당기지 않습니다")
    }

    static func statuses() {
        let now = at(2026, 12, 17, 10, 12)
        let later = Note(repeatRule: .daily, allDay: false, start: 22 * 60 + 30, end: 60)
        expect(later.status(at: now, calendar: calendar) == .later(22 * 60 + 30), "아직 시작 전이면 시작 시각을 알려 줍니다")
        expect(later.status(at: now, calendar: calendar).text == "오늘 22:30부터", "시작 시각 문구")
        let showing = Note(repeatRule: .daily, allDay: false, start: 10 * 60, end: 18 * 60)
        expect(showing.status(at: now, calendar: calendar) == .showing, "시간대 안이면 표시 중입니다")
        let finished = Note(repeatRule: .daily, allDay: false, start: 9 * 60, end: 10 * 60)
        expect(finished.status(at: now, calendar: calendar) == .finished, "오늘 시간대가 지났으면 끝남입니다")
        let resting = Note(repeatRule: .weekly, weekdays: [6], allDay: true)
        expect(resting.status(at: now, calendar: calendar) == .resting, "오늘 반복이 아니면 쉼입니다")
        let noDay = Note(repeatRule: .weekly, weekdays: [], allDay: true)
        expect(noDay.status(at: now, calendar: calendar) == .needsWeekday, "매주인데 요일이 없으면 알려 줍니다")
    }

    static func rotation() {
        let a = Note(text: "A", repeatRule: .daily, allDay: true)
        let b = Note(text: "B", repeatRule: .daily, allDay: true)
        let c = Note(text: "C", repeatRule: .weekly, weekdays: [1], allDay: true)
        let notes = [a, b, c]
        let t0 = at(2026, 12, 17, 10, 0)
        let first = Rotation.note(at: t0, in: notes, calendar: calendar)
        let second = Rotation.note(at: t0.addingTimeInterval(300), in: notes, calendar: calendar)
        let sameSlot = Rotation.note(at: t0.addingTimeInterval(299), in: notes, calendar: calendar)
        expect(first != nil && second != nil && first != second, "겹친 두 장은 5분마다 바뀝니다")
        expect(first == sameSlot, "같은 5분 칸 안에서는 바뀌지 않습니다")
        expect(first != c && second != c, "오늘 반복이 아닌 포스트잇은 돌지 않습니다")
        expect(Rotation.note(at: t0, in: [c], calendar: calendar) == nil, "보일 것이 없으면 nil입니다")
    }

    static func timeline() {
        let now = at(2026, 12, 17, 10, 12)
        let a = Note(text: "A", repeatRule: .daily, allDay: true)
        let b = Note(text: "B", repeatRule: .daily, allDay: true)
        let two = Rotation.slots(from: now, hours: 1, notes: [a, b], calendar: calendar)
        expect(two.first?.date == now, "첫 칸은 지금입니다")
        expect(two.count == 14, "두 장이 겹치면 1시간에 5분 칸 12개와 처음·끝 칸이 생깁니다 (실제 \(two.count))")
        expect(two[1].date == at(2026, 12, 17, 10, 15), "두 번째 칸은 다음 5분 경계입니다")
        let changes = zip(two.dropLast(), two.dropFirst().dropLast()).allSatisfy { $0.note != $1.note }
        expect(changes, "칸마다 포스트잇이 바뀝니다")

        let one = Note(text: "한 장", repeatRule: .daily, allDay: false, start: 10 * 60, end: 11 * 60)
        let single = Rotation.slots(from: now, hours: 6, notes: [one], calendar: calendar)
        expect(single.count == 3, "한 장이면 바뀌는 때(11:00)와 끝 칸만 생깁니다 (실제 \(single.count))")
        expect(single[1].date == at(2026, 12, 17, 11, 0) && single[1].note == nil, "11:00부터 비어 있습니다")
        expect(single.last?.date == now.addingTimeInterval(6 * 3600), "마지막 칸은 6시간 뒤입니다")
    }

    static func storage() {
        let notes = [
            Note(text: "물 한 잔", color: .blue, repeatRule: .weekly, weekdays: [2, 6], monthDay: 0, allDay: false, start: 600, end: 60)
        ]
        do {
            let decoded = try NoteStorage.decode(NoteStorage.encode(notes))
            expect(decoded == notes, "저장한 그대로 읽습니다")
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("sticky-cue-test-\(UUID().uuidString)").appendingPathComponent("notes.json")
            expect(try NoteStorage.load(from: url).isEmpty, "파일이 없으면 빈 목록입니다")
            try NoteStorage.save(notes, to: url)
            expect(try NoteStorage.load(from: url) == notes, "파일에 쓰고 다시 읽습니다")
            try Data("{".utf8).write(to: url)
            var threw = false
            do { _ = try NoteStorage.load(from: url) } catch { threw = true }
            expect(threw, "깨진 파일은 빈 목록이 아니라 오류입니다")
            try? FileManager.default.removeItem(at: url.deletingLastPathComponent())
        } catch {
            expect(false, "저장 검사 중 오류: \(error)")
        }
    }

    static func textFit() {
        let short = TextFit.fontSize(for: "물 한 잔")
        let long = TextFit.fontSize(for: "주간 회고\n· 이번 주에 끝낸 것\n· 다음 주로 넘길 것\n· 막힌 것과 도움이 필요한 것")
        expect(short == TextFit.maximumSize, "짧은 글은 가장 큰 크기입니다 (실제 \(short))")
        expect(long < short && long >= TextFit.minimumSize, "긴 글은 작아지지만 최소 크기 아래로는 내려가지 않습니다 (실제 \(long))")
        expect(TextFit.fontSize(for: "") == TextFit.maximumSize, "빈 글은 가장 큰 크기입니다")
        expect(TextFit.fits("주간 회고\n· 이번 주에 끝낸 것", size: TextFit.fontSize(for: "주간 회고\n· 이번 주에 끝낸 것"), in: TextFit.box), "고른 크기는 칸에 들어갑니다")
    }
}
