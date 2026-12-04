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

        // Browsing: day groups and arrow-key moves.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let day1 = Date(timeIntervalSince1970: 86_400 * 10 + 3_600)
        let groups = ScreenshotTextIndexSupport.dayGroups([
            entry("/3", 1, day1.addingTimeInterval(86_400 + 60)), entry("/2", 1, day1.addingTimeInterval(60)),
            entry("/1", 1, day1)], calendar: calendar)
        suite.expect(groups.map { $0.entries.map(\.path) } == [["/3"], ["/2", "/1"]], "screenshots group by day, newest first")
        suite.expect(ScreenshotTextIndexSupport.moved(nil, by: 3, count: 5) == 0, "the first arrow selects the first result")
        suite.expect(ScreenshotTextIndexSupport.moved(1, by: 3, count: 5) == 4, "down moves a row")
        suite.expect(ScreenshotTextIndexSupport.moved(4, by: 3, count: 5) == 4, "the selection stops at the last result")
        suite.expect(ScreenshotTextIndexSupport.moved(1, by: -3, count: 5) == 0, "and at the first")
        suite.expect(ScreenshotTextIndexSupport.moved(nil, by: 1, count: 0) == nil, "nothing to select in no results")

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
        // Context travels with the file.
        let context = ScreenshotCaptureContext(app: "Slack", title: "general")
        context.write(to: file)
        suite.expect(ScreenshotCaptureContext.read(from: file) == context, "the capture context is read back from the file")
        let slack = entry(file.path, 1, old, "nothing else")
        var tagged = slack
        tagged.context = context
        suite.expect(ScreenshotTextIndexSupport.matches(tagged, query: "slack"), "the app a capture was taken in matches")

        // Spotlight keywords: written on Islet's own, never over someone else's.
        let words = ScreenshotTextIndexSupport.spotlightWords(text: "Invoice INVOICE total: 42 €\nok", app: "Slack")
        suite.expect(words == ["Slack", "Invoice", "total"], "distinct words of three letters or more, got \(words)")
        ScreenshotTextIndexSupport.tagForSpotlight(file, words: ["alpha"])
        suite.expect(ScreenshotTextIndexSupport.hasAttribute(ScreenshotTextIndexSupport.spotlightKeywords, at: file),
                     "keywords are written for Spotlight")
        ScreenshotTextIndexSupport.untagForSpotlight(file)
        suite.expect(!ScreenshotTextIndexSupport.hasAttribute(ScreenshotTextIndexSupport.spotlightKeywords, at: file),
                     "Islet takes its keywords back off")
        let foreign = folder.appendingPathComponent("foreign.png")
        try? FileManager.default.copyItem(at: file, to: foreign)
        let theirs = try! PropertyListSerialization.data(fromPropertyList: ["mine"], format: .binary, options: 0)
        _ = foreign.withUnsafeFileSystemRepresentation { path in
            theirs.withUnsafeBytes { setxattr(path!, ScreenshotTextIndexSupport.spotlightKeywords, $0.baseAddress, theirs.count, 0, 0) }
        }
        ScreenshotTextIndexSupport.tagForSpotlight(foreign, words: ["alpha"])
        ScreenshotTextIndexSupport.untagForSpotlight(foreign)
        suite.expect(ScreenshotTextIndexSupport.hasAttribute(ScreenshotTextIndexSupport.spotlightKeywords, at: foreign),
                     "keywords someone else wrote are left alone")

        // Look: a copy is closest to itself, a different picture is not.
        let other = folder.appendingPathComponent("other.png")
        let shapes = NSImage(size: NSSize(width: 600, height: 160), flipped: false) { rect in
            NSColor.systemBlue.setFill(); rect.fill()
            NSColor.systemYellow.setFill(); NSBezierPath(ovalIn: rect.insetBy(dx: 220, dy: 20)).fill()
            return true
        }
        if let tiff = shapes.tiffRepresentation,
           let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) {
            try? png.write(to: other)
        }
        if let a = ScreenshotTextIndexSupport.lookPrint(at: file).flatMap(ScreenshotTextIndexSupport.unarchiveLook),
           let b = ScreenshotTextIndexSupport.lookPrint(at: foreign).flatMap(ScreenshotTextIndexSupport.unarchiveLook),
           let c = ScreenshotTextIndexSupport.lookPrint(at: other).flatMap(ScreenshotTextIndexSupport.unarchiveLook) {
            let same = ScreenshotTextIndexSupport.lookDistance(a, b) ?? 9
            let different = ScreenshotTextIndexSupport.lookDistance(a, c) ?? 0
            suite.expect(same < 0.1 && different > same, "copies look alike, other pictures do not (\(same) vs \(different))")
        } else {
            suite.expect(false, "the look of a screenshot is read on device")
        }

        // Meaning: one 8-bit vector per line, and the best line decides.
        if let meaning = ScreenshotTextIndexSupport.meaning(of: "Commit staged changes\nPush to the remote branch\nx"),
           let dimension = ScreenshotTextIndexSupport.dimension(for: meaning.language) {
            let lines = ScreenshotTextIndexSupport.lines(from: meaning.vectors, dimension: dimension)
            suite.expect(lines.count == 2, "one vector per line of two words or more")
            let query = ScreenshotTextIndexSupport.queryVector("commit staged changes", language: meaning.language) ?? []
            let best = lines.map { ScreenshotTextIndexSupport.similarity(query, $0) }.max() ?? 0
            suite.expect(best > 0.9, "8-bit vectors keep the meaning of a line, got \(best)")
        } else {
            suite.expect(false, "the on-device sentence model is available")
        }

        let read = ScreenshotTextIndexSupport.recognizeText(at: file) ?? ""
        suite.expect(read.localizedCaseInsensitiveContains("invoice"),
                     "text in a screenshot is recognized on device, got \(read)")
    }
}
