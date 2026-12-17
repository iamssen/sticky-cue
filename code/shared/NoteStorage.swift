import Foundation

/// 포스트잇 파일(App Group 컨테이너의 notes.json) 읽기·쓰기. 편집 앱이 쓰고 위젯이 읽습니다.
enum NoteStorage {
    static let fileName = "notes.json"

    /// Info.plist의 StickyCueAppGroup. build.sh가 서명 인증서의 Team ID로 채웁니다.
    static var appGroup: String? {
        let value = Bundle.main.object(forInfoDictionaryKey: "StickyCueAppGroup") as? String
        return (value?.isEmpty ?? true) ? nil : value
    }

    static var fileURL: URL? {
        guard let group = appGroup,
              let directory = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
        else { return nil }
        return directory.appendingPathComponent(fileName)
    }

    /// 파일이 없으면 빈 목록입니다. 읽거나 해석하지 못하면 오류를 던져, 편집 앱이 빈 목록으로 덮어쓰지 않게 합니다.
    static func load(from url: URL) throws -> [Note] {
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        return try decode(Data(contentsOf: url))
    }

    static func save(_ notes: [Note], to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try encode(notes).write(to: url, options: .atomic)
    }

    static func encode(_ notes: [Note]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(NoteFile(notes: notes))
    }

    static func decode(_ data: Data) throws -> [Note] {
        try JSONDecoder().decode(NoteFile.self, from: data).notes
    }
}
