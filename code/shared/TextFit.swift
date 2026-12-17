import AppKit

/// 포스트잇 글자 크기 맞춤. 편집 앱의 카드와 위젯이 같은 계산을 씁니다.
enum TextFit {
    /// 위젯(중간 크기 344×164)에서 글이 들어가는 안쪽 크기. 위아래 18, 좌우 20 여백
    static let box = CGSize(width: 304, height: 128)
    static let padding = (vertical: 18.0, horizontal: 20.0)
    static let minimumSize: CGFloat = 13
    static let maximumSize: CGFloat = 30
    static let weight: NSFont.Weight = .semibold

    /// box 안에 줄바꿈까지 포함해 들어가는 가장 큰 글자 크기(정수 pt). 빈 글은 가장 큰 크기입니다.
    static func fontSize(for text: String, in box: CGSize = box) -> CGFloat {
        let sample = text.isEmpty ? " " : text
        var low = Int(minimumSize), high = Int(maximumSize)
        while low < high {
            let middle = (low + high + 1) / 2
            if fits(sample, size: CGFloat(middle), in: box) { low = middle } else { high = middle - 1 }
        }
        return CGFloat(low)
    }

    static func fits(_ text: String, size: CGFloat, in box: CGSize) -> Bool {
        let font = NSFont.systemFont(ofSize: size, weight: weight)
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        let rect = (text as NSString).boundingRect(
            with: CGSize(width: box.width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font, .paragraphStyle: style]
        )
        // 단어 하나가 폭보다 길면 글자 단위로 끊기므로, 높이와 함께 가장 긴 단어의 폭도 봅니다.
        let longestWord = text.split(whereSeparator: { $0 == " " || $0 == "\n" })
            .map { (String($0) as NSString).size(withAttributes: [.font: font]).width }
            .max() ?? 0
        return ceil(rect.height) <= box.height && longestWord <= box.width
    }
}
