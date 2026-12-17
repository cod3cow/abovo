import Foundation
import XCTest

final class NoteStoreTests: XCTestCase {
  func testLoadsSettingsFromSharedDataDirectories() throws {
    struct Fixtures: Decodable {
      struct Directories: Decodable {
        struct Example: Decodable {
          struct Frame: Decodable {
            let x: Int, y: Int, width: Int, height: Int
            let maximized: Bool
          }
          let dir: String
          let theme: Theme
          let fontSize: Double
          let window: Frame?
        }
        let cases: [Example]
      }
      let dataDirectories: Directories
    }
    let bundle = Bundle(for: Self.self)
    let url = try XCTUnwrap(bundle.url(forResource: "cases", withExtension: "json"))
    let fixtures = try JSONDecoder().decode(Fixtures.self, from: Data(contentsOf: url))
    let resources = try XCTUnwrap(bundle.resourceURL)
    for example in fixtures.dataDirectories.cases {
      let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
      try FileManager.default.copyItem(at: resources.appendingPathComponent("data/\(example.dir)"), to: directory)
      defer { try? FileManager.default.removeItem(at: directory) }
      let store = try NoteStore(directory: directory)
      XCTAssertEqual(store.loadFontScale(), example.fontSize, example.dir)
      XCTAssertEqual(store.loadTheme(), example.theme, example.dir)
      let frame = example.window.map {
        WindowState(bounds: .init(x: $0.x, y: $0.y, width: $0.width, height: $0.height),
                    isMaximized: $0.maximized)
      }
      XCTAssertEqual(store.loadWindowState(), frame, example.dir)
    }
  }

  func testThemeAndFontScaleRules() {
    XCTAssertEqual(Theme.toggled(shownDark: false, systemDark: false), .dark)
    XCTAssertEqual(Theme.toggled(shownDark: true, systemDark: false), .system)
    XCTAssertEqual(Theme.toggled(shownDark: true, systemDark: true), .light)
    XCTAssertEqual(Theme.toggled(shownDark: false, systemDark: true), .system)
    XCTAssertEqual(FontScale.normalized(1.24), 1.2)
    XCTAssertEqual(FontScale.normalized(0.1), 0.5)
    XCTAssertEqual(FontScale.normalized(12), 2.5)
  }

  func testLegacyNoteCanBeEditedAndReopened() throws {
    for name in ["v1.4.3-light", "v1.6.0-dark"] {
      try checkRoundTrip(fixtureName: name)
    }
  }

  private func checkRoundTrip(fixtureName: String) throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }

    let fixture = try XCTUnwrap(Bundle(for: Self.self).resourceURL)
      .appendingPathComponent("data/\(fixtureName)")
    for name in ["content.txt", "lightTheme"] {
      try FileManager.default.copyItem(
        at: fixture.appendingPathComponent(name), to: directory.appendingPathComponent(name))
    }
    let original = try String(contentsOf: fixture.appendingPathComponent("content.txt"), encoding: .utf8)
    let edited = original + "\n\t[✓] Grüße 👩‍💻"
    do {
      let store = try NoteStore(directory: directory)
      XCTAssertEqual(try store.load(), original)
      try store.save(edited)
    }
    XCTAssertEqual(try NoteStore(directory: directory).load(), edited)
    XCTAssertEqual(try Data(contentsOf: directory.appendingPathComponent("content.txt")), Data(edited.utf8))
    XCTAssertEqual(
      try Data(contentsOf: directory.appendingPathComponent("lightTheme")),
      try Data(contentsOf: fixture.appendingPathComponent("lightTheme")))
  }

  func testImportCopiesAFromScratchProfileOnce() throws {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let source = root.appendingPathComponent("source")
    let target = root.appendingPathComponent("target")
    defer { try? files.removeItem(at: root) }
    let fixture = try XCTUnwrap(Bundle(for: Self.self).resourceURL).appendingPathComponent("data/v1.6.0-dark")
    try files.createDirectory(at: root, withIntermediateDirectories: true)
    try files.copyItem(at: fixture, to: source)
    try Data(#"{"version":"1.6.1"}"#.utf8).write(to: source.appendingPathComponent("hideUpdateMessage"))
    try Data("x".utf8).write(to: source.appendingPathComponent("unknown"))
    try files.createDirectory(at: source.appendingPathComponent("dev"), withIntermediateDirectories: false)
    try Data("dev".utf8).write(to: source.appendingPathComponent("dev/content.txt"))
    // A setting chosen in Abovo before the import wins over the imported one.
    try files.createDirectory(at: target, withIntermediateDirectories: false)
    try Data("2".utf8).write(to: target.appendingPathComponent("fontSize"))

    let store = try NoteStore(directory: target)
    store.importProfile(from: source)
    for name in ["content.txt", "folds", "lightTheme", "theme", "windowstate"] {
      XCTAssertEqual(
        try Data(contentsOf: target.appendingPathComponent(name)),
        try Data(contentsOf: fixture.appendingPathComponent(name)), name)
    }
    XCTAssertEqual(try Data(contentsOf: target.appendingPathComponent("fontSize")), Data("2".utf8))
    for name in ["hideUpdateMessage", "unknown", "dev", "content.txt.tmp"] {
      XCTAssertFalse(files.fileExists(atPath: target.appendingPathComponent(name).path), name)
    }
    XCTAssertFalse(files.fileExists(atPath: source.appendingPathComponent(".lock").path))

    // An existing note is never replaced.
    try store.save("mine")
    try Data("theirs".utf8).write(to: source.appendingPathComponent("content.txt"))
    store.importProfile(from: source)
    XCTAssertEqual(try store.load(), "mine")
    XCTAssertEqual(try Data(contentsOf: source.appendingPathComponent("content.txt")), Data("theirs".utf8))

    // Settings alone are not a profile, and a missing source is fine.
    try files.removeItem(at: source.appendingPathComponent("content.txt"))
    let empty = root.appendingPathComponent("empty")
    let fresh = try NoteStore(directory: empty)
    fresh.importProfile(from: source)
    fresh.importProfile(from: source.appendingPathComponent("missing"))
    XCTAssertNil(try fresh.load())
    XCTAssertFalse(files.fileExists(atPath: empty.appendingPathComponent("theme").path))
  }

  func testMissingAndEmptyNoteAreDistinct() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let store = try NoteStore(directory: directory)
    XCTAssertNil(try store.load())
    try store.save("")
    XCTAssertEqual(try store.load(), "")
  }

  func testFailedSaveCanBeRetried() throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let store = try NoteStore(directory: directory)
    try store.save("original")

    let temporary = directory.appendingPathComponent("content.txt.tmp")
    try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: false)
    XCTAssertThrowsError(try store.save("changed"))
    XCTAssertEqual(try store.load(), "original")
    try FileManager.default.removeItem(at: temporary)

    try store.save("changed")
    XCTAssertEqual(try store.load(), "changed")
  }
}
