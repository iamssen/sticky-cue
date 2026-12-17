import AppKit
import Observation
import WidgetKit

/// 편집 앱의 포스트잇 목록. 고칠 때마다 잠깐 기다렸다가 파일에 쓰고 위젯을 새로 고칩니다.
@MainActor
@Observable
final class NoteStore {
    var notes: [Note] = [] {
        didSet { if canSave { scheduleSave() } }
    }
    /// 방금 만든 포스트잇. 편집 앱이 그 카드에 입력 초점을 둡니다.
    var newNoteID: UUID?
    private(set) var errorMessage: String?

    /// 파일을 읽지 못했으면 쓰지 않습니다. 읽지 못한 파일을 빈 목록으로 덮어쓰지 않기 위해서입니다.
    @ObservationIgnored private var canSave = false
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private var terminateObserver: NSObjectProtocol?

    init() {
        load()
        terminateObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.saveNow() }
        }
    }

    func add() {
        let color = NoteColor.allCases[notes.count % NoteColor.allCases.count]
        let note = Note(color: color)
        newNoteID = note.id
        notes.append(note)
    }

    func remove(_ id: UUID) {
        notes.removeAll { $0.id == id }
    }

    private func load() {
        guard let url = NoteStorage.fileURL else {
            errorMessage = "App Group 폴더를 찾지 못했습니다. build.sh로 서명한 앱인지 확인해 주세요."
            return
        }
        do {
            notes = try NoteStorage.load(from: url)
            canSave = true
        } catch {
            errorMessage = "\(url.path)를 읽지 못해 변경을 저장하지 않습니다: \(error.localizedDescription)"
        }
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            self?.saveNow()
        }
    }

    func saveNow() {
        saveTask?.cancel()
        saveTask = nil
        guard canSave, let url = NoteStorage.fileURL else { return }
        do {
            try NoteStorage.save(notes, to: url)
            errorMessage = nil
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            errorMessage = "저장하지 못했습니다: \(error.localizedDescription)"
        }
    }
}
