// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import AppKit

enum ScreenshotTextIndexTests {
    static func run(_ suite: TestSuite) {
        let old = Date(timeIntervalSince1970: 1_000)
        let new = Date(timeIntervalSince1970: 2_000)
        func entry(_ path: String, _ size: Int64, _ date: Date, _ text: String = "") -> ScreenshotTextEntry {
            ScreenshotTextEntry(path: path, size: size, modified: date, text: text)
        }

        // Only new or changed files are read again; gone files are dropped.
        let plan = ScreenshotTextIndexSupport.plan(
            existing: [entry("/a.png", 10, old, "kept"), entry("/b.png", 10, old), entry("/gone.png", 1, old)],
            onDisk: [ScreenshotFileStamp(path: "/a.png", size: 10, modified: old),
                     ScreenshotFileStamp(path: "/b.png", size: 11, modified: old),
                     ScreenshotFileStamp(path: "/c.png", size: 5, modified: new)])
        suite.expect(plan.keep.map(\.path) == ["/a.png"] && plan.keep.first?.text == "kept",
                     "an unchanged screenshot keeps its read text")
        suite.expect(plan.read.map(\.path) == ["/c.png", "/b.png"],
                     "new and changed screenshots are read, newest first")

        // Matching: every word, any case or accent, file name included.
        let invoice = entry("/x/Facture-42.png", 1, old, "Total due: 1 250 €\nError 500 at checkout")
        suite.expect(ScreenshotTextIndexSupport.matches(invoice, query: "error checkout"), "all words match")
        suite.expect(ScreenshotTextIndexSupport.matches(invoice, query: "ERROR"), "case is ignored")
        suite.expect(ScreenshotTextIndexSupport.matches(invoice, query: "facture"), "the file name matches")
        suite.expect(!ScreenshotTextIndexSupport.matches(invoice, query: "error refund"), "a missing word fails")
        suite.expect(ScreenshotTextIndexSupport.matches(entry("/y.png", 1, old, "Café"), query: "cafe"),
                     "accents are ignored")
        suite.expect(ScreenshotTextIndexSupport.matches(invoice, query: "  "), "an empty query lists all")

        suite.expect(ScreenshotTextIndexSupport.snippet(in: invoice.text, query: "checkout")
                     == "Error 500 at checkout", "the snippet is the matching line")
        let long = String(repeating: "a ", count: 100) + "needle" + String(repeating: " b", count: 100)
        let snippet = ScreenshotTextIndexSupport.snippet(in: long, query: "needle") ?? ""
        suite.expect(snippet.contains("needle") && snippet.hasPrefix("…") && snippet.hasSuffix("…"),
                     "a long line is trimmed around the match")

        // Real recognition and folder listing on a rendered image.
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("islet-search-\(UUID().uuidString)/2026-12", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder.deletingLastPathComponent()) }
        let image = NSImage(size: NSSize(width: 600, height: 160), flipped: false) { rect in
            NSColor.white.setFill(); rect.fill()
            ("Quarterly invoice ready" as NSString).draw(at: NSPoint(x: 20, y: 60), withAttributes: [
                .font: NSFont.systemFont(ofSize: 40), .foregroundColor: NSColor.black])
            return true
        }
        let file = folder.appendingPathComponent("shot.png")
        if let tiff = image.tiffRepresentation, let png = NSBitmapImageRep(data: tiff)?
            .representation(using: .png, properties: [:]) {
            try? png.write(to: file)
        }
        try? Data("not an image".utf8).write(to: folder.appendingPathComponent("notes.txt"))
        let listed = ScreenshotTextIndexSupport.listImages(in: folder.deletingLastPathComponent())
        suite.expect(listed.map { URL(fileURLWithPath: $0.path).lastPathComponent } == ["shot.png"],
                     "images in dated subfolders are found, other files ignored")
        // The macOS folder: top level only, and only files marked as screenshots.
        let mac = folder.deletingLastPathComponent()
        try? FileManager.default.copyItem(at: file, to: mac.appendingPathComponent("plain.png"))
        try? FileManager.default.copyItem(at: file, to: mac.appendingPathComponent("marked.png"))
        ScreenshotSupport.markAsScreenCapture(mac.appendingPathComponent("marked.png"))
        let macListed = ScreenshotTextIndexSupport.listImages(in: mac, onlyMacScreenshots: true)
        suite.expect(macListed.map { URL(fileURLWithPath: $0.path).lastPathComponent } == ["marked.png"],
                     "from the macOS folder only marked screenshots at the top level are read")
        let home = "/Users/me"
        suite.expect(ScreenshotTextIndexSupport.macScreenshotFolder(location: nil, home: home).path == "/Users/me/Desktop",
                     "macOS saves to the Desktop by default")
        suite.expect(ScreenshotTextIndexSupport.macScreenshotFolder(location: "~/Documents/screenshots", home: home).path
                     == "/Users/me/Documents/screenshots", "a chosen macOS folder is followed")
        let read = ScreenshotTextIndexSupport.recognizeText(at: file) ?? ""
        suite.expect(read.localizedCaseInsensitiveContains("invoice"),
                     "text in a screenshot is recognized on device, got \(read)")
    }
}
