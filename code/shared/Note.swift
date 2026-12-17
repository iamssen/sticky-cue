import Foundation

/// 포스트잇 색. 편집 앱의 카드와 위젯이 같은 색을 씁니다.
enum NoteColor: String, Codable, CaseIterable, Sendable {
    case yellow, pink, green, blue, purple, gray

    var name: String {
        switch self {
        case .yellow: "노랑"
        case .pink: "분홍"
        case .green: "초록"
        case .blue: "파랑"
        case .purple: "보라"
        case .gray: "회색"
        }
    }

    /// 카드와 위젯 배경색(sRGB 0~1). 위젯은 이 색에 투명도를 더해 씁니다.
    var rgb: (red: Double, green: Double, blue: Double) {
        switch self {
        case .yellow: (1.000, 0.839, 0.310)
        case .pink: (1.000, 0.639, 0.769)
        case .green: (0.588, 0.878, 0.627)
        case .blue: (0.549, 0.769, 1.000)
        case .purple: (0.769, 0.651, 1.000)
        case .gray: (0.886, 0.886, 0.910)
        }
    }

    /// 색 고르기 점의 색
    var swatch: (red: Double, green: Double, blue: Double) {
        switch self {
        case .yellow: (0.961, 0.769, 0.192)
        case .pink: (0.949, 0.478, 0.651)
        case .green: (0.361, 0.761, 0.455)
        case .blue: (0.353, 0.620, 0.941)
        case .purple: (0.612, 0.482, 0.941)
        case .gray: (0.663, 0.663, 0.706)
        }
    }
}

enum RepeatRule: String, Codable, CaseIterable, Sendable {
    case daily, weekly, monthly

    var name: String {
        switch self {
        case .daily: "매일"
        case .weekly: "매주"
        case .monthly: "매월"
        }
    }
}

/// 포스트잇 한 장과 그 스케줄
struct Note: Codable, Identifiable, Equatable, Sendable {
    /// 매월 반복에서 말일을 뜻하는 monthDay 값
    static let lastDayOfMonth = 0

    var id: UUID
    var text: String
    var color: NoteColor
    var repeatRule: RepeatRule
    /// 매주 반복의 요일. Calendar의 weekday 값(1 = 일요일 … 7 = 토요일)
    var weekdays: Set<Int>
    /// 매월 반복의 날짜. 1~31, 0이면 말일
    var monthDay: Int
    var allDay: Bool
    /// 시작·끝 시각(자정부터 분). 끝이 시작보다 이르거나 같으면 다음 날까지 이어집니다.
    var start: Int
    var end: Int

    init(
        id: UUID = UUID(),
        text: String = "",
        color: NoteColor = .yellow,
        repeatRule: RepeatRule = .daily,
        weekdays: Set<Int> = [2, 3, 4, 5, 6],
        monthDay: Int = 1,
        allDay: Bool = true,
        start: Int = 9 * 60,
        end: Int = 18 * 60
    ) {
        self.id = id
        self.text = text
        self.color = color
        self.repeatRule = repeatRule
        self.weekdays = weekdays
        self.monthDay = monthDay
        self.allDay = allDay
        self.start = start
        self.end = end
    }

    /// 시간대가 자정을 넘는지
    var isOvernight: Bool { !allDay && end <= start }
}

/// App Group 컨테이너에 저장하는 파일 형식
struct NoteFile: Codable, Equatable {
    var version = 1
    var notes: [Note]
}
