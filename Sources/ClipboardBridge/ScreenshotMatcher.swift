import Foundation

struct SavedScreenshot: Equatable, Sendable {
    let url: URL
    let size: Int
    let created: Date
    let modified: Date

    static let keys: Set<URLResourceKey> = [
        .isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey,
        .creationDateKey, .contentModificationDateKey,
    ]

    init?(_ url: URL) {
        guard let values = try? url.resourceValues(forKeys: Self.keys),
              values.isRegularFile == true, values.isSymbolicLink == false,
              let size = values.fileSize, let created = values.creationDate,
              let modified = values.contentModificationDate else { return nil }
        self.url = url
        self.size = size
        self.created = created
        self.modified = modified
    }

    func stillExists() -> Bool {
        // Directory enumerators prefetch and cache URL resource values.
        let freshURL = URL(fileURLWithPath: url.path)
        guard let current = SavedScreenshot(freshURL) else { return false }
        return current.size == size && current.created == created && current.modified == modified
    }
}

enum ScreenshotMatcher {
    static let imageTypesByExtension = [
        "png": "public.png", "tif": "public.tiff", "tiff": "public.tiff",
        "jpg": "public.jpeg", "jpeg": "public.jpeg", "heic": "public.heic",
        "webp": "org.webmproject.webp", "avif": "public.avif",
    ]

    enum Match {
        case none, ambiguous, unique(SavedScreenshot)
    }

    static func find(in directory: URL, images: [String: Data], since: Date) -> Match {
        var enumerationFailed = false
        guard let files = FileManager.default.enumerator(
            at: directory,
            includingPropertiesForKeys: Array(SavedScreenshot.keys),
            options: [.skipsHiddenFiles, .skipsPackageDescendants],
            errorHandler: { _, _ in enumerationFailed = true; return false }
        ) else { return .none }

        let result = find(in: files.lazy.compactMap { $0 as? URL }, images: images, since: since)
        return enumerationFailed ? .none : result
    }

    static func find(in files: some Sequence<URL>, images: [String: Data], since: Date) -> Match {
        var match: SavedScreenshot?
        for url in files {
            guard !Task.isCancelled else { return .none }
            guard let type = imageTypesByExtension[url.pathExtension.lowercased()],
                  let image = images[type],
                  let file = SavedScreenshot(url), file.size == image.count,
                  file.created >= since, file.modified >= since,
                  let fileData = try? Data(contentsOf: url),
                  fileData == image, file.stillExists() else { continue }
            guard match == nil else { return .ambiguous }
            match = file
        }
        guard let match else { return .none }
        return .unique(match)
    }
}
