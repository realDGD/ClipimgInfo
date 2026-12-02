import CoreServices
import Foundation

final class ScreenshotEvents {
    enum Event {
        case files(Set<URL>, rescan: Bool)
        case rootChanged
    }

    private final class Callback {
        let receive: @MainActor (Event) -> Void

        init(_ receive: @escaping @MainActor (Event) -> Void) {
            self.receive = receive
        }
    }

    private let stream: FSEventStreamRef

    @MainActor
    init?(directory: URL, receive: @escaping @MainActor (Event) -> Void) {
        let receiver = Callback(receive)
        var context = FSEventStreamContext(
            version: 0,
            info: Unmanaged.passUnretained(receiver).toOpaque(),
            retain: { raw in
                guard let raw else { return nil }
                _ = Unmanaged<Callback>.fromOpaque(raw).retain()
                return raw
            },
            release: { raw in
                if let raw { Unmanaged<Callback>.fromOpaque(raw).release() }
            },
            copyDescription: nil
        )
        let options = kFSEventStreamCreateFlagUseCFTypes | kFSEventStreamCreateFlagFileEvents
            | kFSEventStreamCreateFlagNoDefer | kFSEventStreamCreateFlagWatchRoot
        guard let stream = FSEventStreamCreate(
            nil, { _, info, count, rawPaths, flags, _ in
                guard let info, let paths = Unmanaged<NSArray>.fromOpaque(rawPaths)
                    .takeUnretainedValue() as? [String] else { return }
                let receiver = Unmanaged<Callback>.fromOpaque(info).takeUnretainedValue()
                let batch = zip(paths, UnsafeBufferPointer(start: flags, count: count))
                let rootChanged = FSEventStreamEventFlags(kFSEventStreamEventFlagRootChanged)
                let mustScan = FSEventStreamEventFlags(kFSEventStreamEventFlagMustScanSubDirs)
                let isFile = FSEventStreamEventFlags(kFSEventStreamEventFlagItemIsFile)
                let writes = FSEventStreamEventFlags(kFSEventStreamEventFlagItemCreated
                    | kFSEventStreamEventFlagItemRenamed | kFSEventStreamEventFlagItemModified)
                var candidates = Set<URL>()
                var rescan = false
                for (path, flag) in batch {
                    if flag & rootChanged != 0 {
                        MainActor.assumeIsolated { receiver.receive(.rootChanged) }
                        return
                    }
                    rescan = rescan || flag & mustScan != 0
                    guard flag & isFile != 0, flag & writes != 0 else { continue }
                    let url = URL(fileURLWithPath: path)
                    guard !url.lastPathComponent.hasPrefix("."),
                          ScreenshotMatcher.imageTypesByExtension[url.pathExtension.lowercased()] != nil else { continue }
                    candidates.insert(url)
                }
                if rescan || !candidates.isEmpty {
                    let event = Event.files(candidates, rescan: rescan)
                    MainActor.assumeIsolated { receiver.receive(event) }
                }
            }, &context, [directory.path] as CFArray, FSEventStreamEventId(kFSEventStreamEventIdSinceNow),
            0.05, FSEventStreamCreateFlags(options)
        ) else { return nil }

        FSEventStreamSetDispatchQueue(stream, .main)
        guard FSEventStreamStart(stream) else {
            FSEventStreamInvalidate(stream)
            FSEventStreamRelease(stream)
            return nil
        }
        self.stream = stream
    }

    deinit {
        FSEventStreamStop(stream)
        FSEventStreamInvalidate(stream)
        FSEventStreamRelease(stream)
    }
}
