import SwiftUI

extension NoteColor {
    var fill: Color { Color(.sRGB, red: rgb.red, green: rgb.green, blue: rgb.blue) }
    var swatchColor: Color { Color(.sRGB, red: swatch.red, green: swatch.green, blue: swatch.blue) }
}

/// 포스트잇 글자색(카드 색과 상관없이 짙은 갈색)
let noteInk = Color(.sRGB, red: 0.165, green: 0.141, blue: 0.094)

/// 위젯과 편집 앱이 함께 쓰는 포스트잇 글자 모양: 가운데 정렬, 칸에 맞춘 크기
struct NoteTextStyle: ViewModifier {
    let text: String

    func body(content: Content) -> some View {
        content
            .font(.system(size: TextFit.fontSize(for: text), weight: .semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(noteInk)
    }
}

extension View {
    func noteTextStyle(_ text: String) -> some View { modifier(NoteTextStyle(text: text)) }
}
