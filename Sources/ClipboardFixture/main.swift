import AppKit

// Writes a named test pasteboard from a process other than the bridge.
let arguments = CommandLine.arguments
guard arguments.count == 3, arguments[1].hasPrefix("ClipimgInfo-test-") else { exit(2) }
let pasteboard = NSPasteboard(name: NSPasteboard.Name(arguments[1]))
let data = try Data(contentsOf: URL(fileURLWithPath: arguments[2]))
let metadata = NSPasteboard.PasteboardType("test.clipimginfo.binary-metadata")
guard let tiff = NSBitmapImageRep(data: data)?.tiffRepresentation else { exit(3) }
pasteboard.declareTypes([.png, .tiff, metadata], owner: nil)
guard pasteboard.setData(data, forType: .png),
      pasteboard.setData(tiff, forType: .tiff),
      pasteboard.setData(Data([0x00, 0xff, 0x80]), forType: metadata) else { exit(1) }
