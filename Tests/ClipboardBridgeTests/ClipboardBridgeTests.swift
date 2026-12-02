import AppKit
import XCTest
@testable import ClipboardBridge

final class ClipboardBridgeTests: XCTestCase {
    @MainActor
    func testDelayedSaveAddsURLAndKeepsAllRepresentationsFromAnotherProcess() async throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let saved = directory.appendingPathComponent("MacShot", isDirectory: true)
        try FileManager.default.createDirectory(at: saved, withIntermediateDirectories: false)
        let png = try makePNG()
        let written = directory.appendingPathComponent("fixture.png")
        let destination = saved.appendingPathComponent("截图 Sample.png")
        let board = makePasteboard()
        defer { board.releaseGlobally() }
        let bridge = ClipboardBridge(pasteboard: board, directory: saved)
        defer { bridge.stop() }
        XCTAssertTrue(bridge.start())

        try png.write(to: written)
        try seed(board, with: written)
        let originalCount = board.changeCount
        let original = try XCTUnwrap(board.pasteboardItems?.first)
        let types = original.types
        let originalData = try types.map { try XCTUnwrap(original.data(forType: $0)) }
        try await Task.sleep(for: .milliseconds(80))
        XCTAssertFalse(board.pasteboardItems?.first?.types.contains(.fileURL) ?? true)
        try FileManager.default.moveItem(at: written, to: destination)

        try await waitForFileReference(on: board)
        let updated = try XCTUnwrap(board.pasteboardItems?.first)
        XCTAssertEqual(board.changeCount, originalCount + 1)
        XCTAssertEqual(board.pasteboardItems?.count, 1)
        XCTAssertEqual(updated.types, types + [.fileURL, ClipboardBridge.modified])
        XCTAssertEqual(try types.map { try XCTUnwrap(updated.data(forType: $0)) }, originalData)
        XCTAssertEqual(updated.string(forType: ClipboardBridge.modified), String(originalCount))
        let url = board.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true])?.first as? URL
        XCTAssertEqual(url?.resolvingSymlinksInPath(), destination.resolvingSymlinksInPath())
        XCTAssertEqual(try Data(contentsOf: destination), png)
        XCTAssertNotNil(NSImage(pasteboard: board))
    }

    @MainActor
    func testAtomicSaveInSubfolderBeforeClipboardCopy() async throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let saved = directory.appendingPathComponent("MacShot", isDirectory: true)
        try FileManager.default.createDirectory(at: saved, withIntermediateDirectories: false)
        let subfolder = saved.appendingPathComponent("December", isDirectory: true)
        let board = makePasteboard()
        defer { board.releaseGlobally() }
        let bridge = ClipboardBridge(pasteboard: board, directory: saved)
        defer { bridge.stop() }
        XCTAssertTrue(bridge.start())

        try FileManager.default.createDirectory(at: subfolder, withIntermediateDirectories: false)
        let file = subfolder.appendingPathComponent("Screenshot.png")
        try makePNG().write(to: file, options: .atomic)
        try await Task.sleep(for: .milliseconds(280))
        try seed(board, with: file)
        let count = board.changeCount

        try await waitForFileReference(on: board)
        let item = try XCTUnwrap(board.pasteboardItems?.first)
        XCTAssertEqual(item.string(forType: ClipboardBridge.modified), String(count))
        XCTAssertEqual(item.string(forType: .fileURL).flatMap { URL(string: $0) }?.resolvingSymlinksInPath(),
                       file.resolvingSymlinksInPath())
    }

    @MainActor
    func testClipboardCopyWithoutFileEventDoesNotPublish() async throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("Existing.png")
        try makePNG().write(to: file)
        let board = makePasteboard()
        defer { board.releaseGlobally() }
        let bridge = ClipboardBridge(pasteboard: board, directory: directory)
        defer { bridge.stop() }
        XCTAssertTrue(bridge.start())

        try seed(board, with: file)
        let count = board.changeCount
        try await Task.sleep(for: .milliseconds(450))
        XCTAssertEqual(board.changeCount, count)
        XCTAssertFalse(board.pasteboardItems?.first?.types.contains(.fileURL) ?? true)
    }

    @MainActor
    func testStopCancelsWorkForAlreadySavedFiles() async throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let board = makePasteboard()
        defer { board.releaseGlobally() }
        let bridge = ClipboardBridge(pasteboard: board, directory: directory)
        defer { bridge.stop() }
        XCTAssertTrue(bridge.start())

        let file = directory.appendingPathComponent("Screenshot.png")
        try makePNG().write(to: file, options: .atomic)
        try await Task.sleep(for: .milliseconds(180))
        bridge.stop()
        XCTAssertFalse(bridge.isRunning)
        try seed(board, with: file)
        let count = board.changeCount
        try await Task.sleep(for: .milliseconds(450))
        XCTAssertEqual(board.changeCount, count)
    }

    @MainActor
    func testClipboardGenerationAndDeletedFilePreventRewrite() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("fixture.png")
        try makePNG().write(to: file)
        let screenshot = try XCTUnwrap(SavedScreenshot(file))
        let board = makePasteboard()
        defer { board.releaseGlobally() }
        let bridge = ClipboardBridge(pasteboard: board, directory: directory)

        try seed(board, with: file)
        let oldCount = board.changeCount
        try seed(board, with: file)
        let currentCount = board.changeCount
        XCTAssertNotEqual(oldCount, currentCount)
        XCTAssertFalse(bridge.publish(screenshot, replacing: oldCount))
        try FileManager.default.removeItem(at: file)
        XCTAssertFalse(bridge.publish(screenshot, replacing: currentCount))
        XCTAssertEqual(board.changeCount, currentCount)
        XCTAssertFalse(board.pasteboardItems?.first?.types.contains(.fileURL) ?? true)
    }

    func testMatcherRejectsAmbiguousAndUnrelatedFiles() throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let png = try makePNG()
        let since = Date().addingTimeInterval(-5)
        let first = directory.appendingPathComponent("first.png")
        try png.write(to: first)
        let different = directory.appendingPathComponent("different.png")
        try Data(repeating: 0, count: png.count).write(to: different)
        let images = ["public.png": png]

        guard case .unique(let match) = ScreenshotMatcher.find(in: directory, images: images, since: since) else {
            return XCTFail("Expected the only matching file")
        }
        XCTAssertEqual(match.url.standardizedFileURL, first.standardizedFileURL)
        try png.write(to: directory.appendingPathComponent("duplicate.png"))
        guard case .ambiguous = ScreenshotMatcher.find(in: directory, images: images, since: since) else {
            return XCTFail("Expected identical files to be ambiguous")
        }
        guard case .none = ScreenshotMatcher.find(in: directory, images: images, since: Date().addingTimeInterval(60)) else {
            return XCTFail("Expected old copies to be excluded")
        }
    }

    @MainActor
    func testIgnoresAutoGeneratedAndMultiItemClipboard() async throws {
        let directory = try makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let png = try makePNG()
        let board = makePasteboard()
        defer { board.releaseGlobally() }
        let bridge = ClipboardBridge(pasteboard: board, directory: directory)
        defer { bridge.stop() }
        XCTAssertTrue(bridge.start())

        func imageItem() -> NSPasteboardItem {
            let item = NSPasteboardItem()
            item.setData(png, forType: .png)
            item.setData(png, forType: .tiff)
            return item
        }
        let generated = imageItem()
        generated.setString("", forType: NSPasteboard.PasteboardType("org.nspasteboard.AutoGeneratedType"))
        for (index, items) in [[generated], [imageItem(), imageItem()]].enumerated() {
            board.clearContents()
            XCTAssertTrue(board.writeObjects(items))
            let count = board.changeCount
            let file = directory.appendingPathComponent("fixture-\(index).png")
            try png.write(to: file, options: .atomic)
            try await Task.sleep(for: .milliseconds(200))
            XCTAssertEqual(board.changeCount, count)
            try FileManager.default.removeItem(at: file)
        }
    }

    @MainActor
    private func waitForFileReference(on board: NSPasteboard) async throws {
        for _ in 0..<60 {
            if board.pasteboardItems?.first?.types.contains(.fileURL) == true { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        XCTFail("The file event did not lead to a clipboard file reference")
    }

    @MainActor
    private func makePasteboard() -> NSPasteboard {
        NSPasteboard(name: NSPasteboard.Name("ClipimgInfo-test-\(UUID().uuidString)"))
    }

    private func makeDirectory() throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        return directory
    }

    private func makePNG() throws -> Data {
        let image = try XCTUnwrap(NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: 2, pixelsHigh: 2, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ))
        image.setColor(NSColor(deviceRed: 0, green: 0.8, blue: 0.2, alpha: 1), atX: 0, y: 0)
        return try XCTUnwrap(image.representation(using: .png, properties: [:]))
    }

    @MainActor
    private func seed(_ board: NSPasteboard, with file: URL) throws {
        let products = Bundle(for: Self.self).bundleURL.deletingLastPathComponent()
        let process = Process()
        process.executableURL = products.appendingPathComponent("ClipboardFixture")
        process.arguments = [board.name.rawValue, file.path]
        try process.run()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0)
    }
}
