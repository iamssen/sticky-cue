import SwiftUI
import WidgetKit

struct NoteEntry: TimelineEntry {
    let date: Date
    let note: Note?
}

struct NoteProvider: TimelineProvider {
    /// 한 번에 만드는 timeline 길이. 끝나면 위젯이 파일을 다시 읽어 새로 만듭니다.
    static let hours = 6

    func placeholder(in context: Context) -> NoteEntry {
        NoteEntry(date: .now, note: Note(text: "Sticky Cue"))
    }

    func getSnapshot(in context: Context, completion: @escaping (NoteEntry) -> Void) {
        let notes = loadNotes()
        let shown = Rotation.note(at: .now, in: notes, calendar: .current)
        // 위젯 갤러리 미리보기에는 지금 보일 것이 없어도 첫 포스트잇을 보여 줍니다.
        completion(NoteEntry(date: .now, note: shown ?? (context.isPreview ? notes.first ?? placeholderNote : nil)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NoteEntry>) -> Void) {
        let slots = Rotation.slots(from: .now, hours: Self.hours, notes: loadNotes(), calendar: .current)
        completion(Timeline(entries: slots.map { NoteEntry(date: $0.date, note: $0.note) }, policy: .atEnd))
    }

    private var placeholderNote: Note { Note(text: "Sticky Cue") }

    private func loadNotes() -> [Note] {
        guard let url = NoteStorage.fileURL else { return [] }
        return (try? NoteStorage.load(from: url)) ?? []
    }
}

struct NoteWidgetView: View {
    let entry: NoteEntry

    var body: some View {
        Group {
            if let note = entry.note, !note.text.isEmpty {
                Text(note.text)
                    .noteTextStyle(note.text)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.vertical, TextFit.padding.vertical)
                    .padding(.horizontal, TextFit.padding.horizontal)
            } else {
                Color.clear
            }
        }
        .containerBackground(for: .widget) {
            if let note = entry.note {
                note.color.fill.opacity(0.85)
            } else {
                // 지금 보일 포스트잇이 없을 때는 글 없이 옅은 칸만 둡니다.
                Color.white.opacity(0.12)
            }
        }
    }
}

@main
struct StickyCueWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "StickyCue", provider: NoteProvider()) { entry in
            NoteWidgetView(entry: entry)
        }
        .configurationDisplayName("Sticky Cue")
        .description("정해진 때에 포스트잇을 보여 줍니다. 여러 장이 겹치면 5분마다 바뀝니다.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}
