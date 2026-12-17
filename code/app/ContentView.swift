import AppKit
import SwiftUI

struct ContentView: View {
    @Environment(NoteStore.self) private var store
    @FocusState private var focusedNote: UUID?

    var body: some View {
        @Bindable var store = store
        VStack(spacing: 0) {
            header
            if let message = store.errorMessage {
                Text(message)
                    .font(.system(size: 12, weight: .medium))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .glassEffect(.regular.tint(.orange.opacity(0.5)), in: .capsule)
                    .padding(.bottom, 8)
            }
            TimelineView(.everyMinute) { context in
                if store.notes.isEmpty {
                    AddNoteButton { store.add() }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.bottom, 60)
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 344, maximum: 344), spacing: 32)],
                            spacing: 28
                        ) {
                            ForEach($store.notes) { $note in
                                NoteItemView(note: $note, now: context.date, focusedNote: $focusedNote) {
                                    store.remove(note.id)
                                }
                            }
                            VStack(spacing: 8) {
                                Color.clear.frame(height: 22)
                                AddNoteButton { store.add() }
                                Spacer(minLength: 0)
                            }
                        }
                        .padding(.horizontal, 52)
                        .padding(.top, 8)
                        .padding(.bottom, 40)
                    }
                    .scrollContentBackground(.hidden)
                    // 창의 빈 곳을 누르면 편집을 끝냅니다. 카드와 컨트롤의 동작이 먼저입니다.
                    .onTapGesture { focusedNote = nil }
                }
            }
        }
        .frame(minWidth: 448, idealWidth: 1200, minHeight: 420, idealHeight: 800)
        .background(WindowGlass().ignoresSafeArea())
        .onChange(of: store.newNoteID) { _, id in
            guard let id else { return }
            store.newNoteID = nil
            // 새 카드가 그려진 다음에 초점을 옮겨야 합니다.
            DispatchQueue.main.async { focusedNote = id }
        }
    }

    /// 창 왼쪽 위의 신호등 버튼 옆 제목
    private var header: some View {
        HStack {
            Text("Sticky Cue")
                .font(.system(size: 15, weight: .bold))
            Spacer()
        }
        .padding(.leading, 86)
        .frame(height: 30)
        .padding(.top, -31)
        .padding(.bottom, 21)
    }
}

/// 위젯 중간 크기와 같은 점선 칸. + 아이콘만 둡니다.
struct AddNoteButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 26, weight: .light))
                .frame(width: 344, height: 164)
                .background(.white.opacity(0.14), in: .rect(cornerRadius: 22))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .strokeBorder(.white.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
                )
                .contentShape(.rect(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("새 포스트잇")
    }
}

/// 창 전체를 어둡게 칠한 Clear glass로 둡니다. 바탕화면이 비쳐 위젯이 어떻게 보일지 짐작할 수 있고,
/// 어두운 바탕이라 바탕화면 색과 상관없이 흰 글자가 읽힙니다.
struct WindowGlass: NSViewRepresentable {
    func makeNSView(context: Context) -> NSGlassEffectView {
        let view = NSGlassEffectView()
        view.style = .clear
        view.tintColor = NSColor.black.withAlphaComponent(0.35)
        DispatchQueue.main.async { Self.configure(view.window) }
        return view
    }

    func updateNSView(_ view: NSGlassEffectView, context: Context) {
        Self.configure(view.window)
    }

    private static func configure(_ window: NSWindow?) {
        guard let window else { return }
        window.isOpaque = false
        // 어두운 glass에 맞춰 시스템 설정과 상관없이 다크 모드로 그립니다.
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = .clear
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
    }
}
