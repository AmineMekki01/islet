// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import AppKit
import ImageIO
import NaturalLanguage
import Vision

/// Which app and window a screenshot was taken of. Kept on the file itself,
/// as an extended attribute, so it survives the index being cleared.
struct ScreenshotCaptureContext: Codable, Equatable {
    var app: String?
    var title: String?

    static let attribute = "com.aminemekki.islet.capture-context"

    /// The topmost window under the middle of the captured area that is not
    /// Islet's own, or the frontmost app when no window is found.
    static func current(for cocoaRect: CGRect) -> ScreenshotCaptureContext? {
        let own = ProcessInfo.processInfo.processIdentifier
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        // Window bounds are in top-left-origin coordinates.
        let point = CGPoint(x: cocoaRect.midX, y: primaryHeight - cocoaRect.midY)
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
            as? [[String: Any]] ?? []
        for window in windows {
            guard (window[kCGWindowLayer as String] as? Int) == 0,
                  let pid = window[kCGWindowOwnerPID as String] as? Int32, pid != own,
                  let boundsInfo = window[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: boundsInfo),
                  bounds.contains(point) else { continue }
            let app = NSRunningApplication(processIdentifier: pid)?.localizedName
                ?? window[kCGWindowOwnerName as String] as? String
            let title = (window[kCGWindowName as String] as? String).flatMap { $0.isEmpty ? nil : $0 }
            return ScreenshotCaptureContext(app: app, title: title)
        }
        guard let front = NSWorkspace.shared.frontmostApplication, front.processIdentifier != own else { return nil }
        return ScreenshotCaptureContext(app: front.localizedName, title: nil)
    }

    func write(to url: URL) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return }
            _ = data.withUnsafeBytes { setxattr(path, Self.attribute, $0.baseAddress, data.count, 0, XATTR_NOFOLLOW) }
        }
    }

    static func read(from url: URL) -> ScreenshotCaptureContext? {
        url.withUnsafeFileSystemRepresentation { path -> ScreenshotCaptureContext? in
            guard let path else { return nil }
            let size = getxattr(path, attribute, nil, 0, 0, XATTR_NOFOLLOW)
            guard size > 0, size < 16_384 else { return nil }
            var data = Data(count: size)
            let read = data.withUnsafeMutableBytes { getxattr(path, attribute, $0.baseAddress, size, 0, XATTR_NOFOLLOW) }
            guard read == size else { return nil }
            return try? JSONDecoder().decode(ScreenshotCaptureContext.self, from: data)
        }
    }
}

/// The text read from one screenshot, with the file stamp it was read from.
struct ScreenshotTextEntry: Codable, Equatable {
    let path: String
    let size: Int64
    let modified: Date
    var text: String
    /// Where it was taken, for captures Islet made.
    var context: ScreenshotCaptureContext? = nil
    /// What the text is about, for search by meaning; Float32, little-endian.
    var meaning: Data? = nil
    var meaningLanguage: String? = nil
    /// How it looks, for Find Similar; empty when it could not be read.
    var look: Data? = nil

    var url: URL { URL(fileURLWithPath: path) }
    var stamp: ScreenshotFileStamp { ScreenshotFileStamp(path: path, size: size, modified: modified) }
}

struct ScreenshotFileStamp: Equatable, Hashable {
    let path: String
    let size: Int64
    let modified: Date
}

/// Pure pieces of the screenshot search: which files to read, how to read
/// them and what matches. Everything runs on this Mac.
enum ScreenshotTextIndexSupport {
    static let imageExtensions: Set<String> = ["png", "jpg", "jpeg", "heic", "tif", "tiff"]

    /// Images under `folder`. Islet's folder is walked with its dated
    /// subfolders; the macOS screenshot folder (often the Desktop) only at
    /// its top level and only for files macOS marked as screenshots.
    static func listImages(in folder: URL, onlyMacScreenshots: Bool = false) -> [ScreenshotFileStamp] {
        let keys: [URLResourceKey] = [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]
        var options: FileManager.DirectoryEnumerationOptions = [.skipsHiddenFiles, .skipsPackageDescendants]
        if onlyMacScreenshots { options.insert(.skipsSubdirectoryDescendants) }
        guard let walker = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: keys,
                                                          options: options)
        else { return [] }
        var stamps: [ScreenshotFileStamp] = []
        for case let url as URL in walker where imageExtensions.contains(url.pathExtension.lowercased()) {
            if onlyMacScreenshots, !isMarkedScreenCapture(url) { continue }
            guard let values = try? url.resourceValues(forKeys: Set(keys)),
                  values.isRegularFile == true,
                  let size = values.fileSize,
                  let modified = values.contentModificationDate else { continue }
            stamps.append(ScreenshotFileStamp(path: url.path, size: Int64(size), modified: modified))
        }
        return stamps
    }

    /// The flag macOS (and Islet) put on a screenshot file.
    static func isMarkedScreenCapture(_ url: URL) -> Bool {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return false }
            return getxattr(path, "com.apple.metadata:kMDItemIsScreenCapture", nil, 0, 0, XATTR_NOFOLLOW) > 0
        }
    }

    /// Where macOS's own ⌘⇧3/⌘⇧4 screenshots go: its chosen folder or the Desktop.
    static func macScreenshotFolder(location: String?, home: String) -> URL {
        var path = location?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if path == "~" { path = home } else if path.hasPrefix("~/") { path = home + path.dropFirst() }
        if !path.hasPrefix("/") { path = home + "/Desktop" }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    /// Entries whose file is unchanged are kept; new or changed files are
    /// read; entries for files that are gone are dropped.
    static func plan(existing: [ScreenshotTextEntry],
                     onDisk: [ScreenshotFileStamp]) -> (keep: [ScreenshotTextEntry], read: [ScreenshotFileStamp]) {
        let known = Dictionary(existing.map { ($0.path, $0) }, uniquingKeysWith: { first, _ in first })
        var keep: [ScreenshotTextEntry] = []
        var read: [ScreenshotFileStamp] = []
        for stamp in onDisk {
            if let entry = known[stamp.path], entry.stamp == stamp {
                keep.append(entry)
            } else {
                read.append(stamp)
            }
        }
        // Newest first, so the screenshots people look for most get searchable first.
        return (keep, read.sorted { $0.modified > $1.modified })
    }

    /// The text in an image, read offline with Vision. Empty when it has none.
    /// ponytail: one pass over the whole image; a very tall scrolling capture
    /// is downscaled by Vision and small text in it can be missed. Tile it
    /// like ScreenshotEditorController.recognizeText if that shows up.
    static func recognizeText(at url: URL) -> String? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.automaticallyDetectsLanguage = true
        do {
            try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        } catch {
            return nil
        }
        return (request.results ?? [])
            .compactMap { $0.topCandidates(1).first?.string }
            .joined(separator: "\n")
    }

    /// Every word of the query must appear in the text or the file name,
    /// ignoring case and accents.
    static func matches(_ entry: ScreenshotTextEntry, query: String) -> Bool {
        let words = query.split(whereSeparator: \.isWhitespace)
        guard !words.isEmpty else { return true }
        let haystack = [entry.text, entry.url.lastPathComponent, entry.context?.app ?? "", entry.context?.title ?? ""]
            .joined(separator: "\n")
        return words.allSatisfy {
            haystack.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    /// The line around the first match, trimmed to about `limit` characters.
    static func snippet(in text: String, query: String, limit: Int = 90) -> String? {
        guard let word = query.split(whereSeparator: \.isWhitespace).first,
              let hit = text.range(of: word, options: [.caseInsensitive, .diacriticInsensitive])
        else { return nil }
        let lineStart = text[..<hit.lowerBound].lastIndex(of: "\n").map { text.index(after: $0) } ?? text.startIndex
        let lineEnd = text[hit.upperBound...].firstIndex(of: "\n") ?? text.endIndex
        let line = String(text[lineStart..<lineEnd]).trimmingCharacters(in: .whitespaces)
        guard line.count > limit else { return line }
        let offset = text.distance(from: lineStart, to: hit.lowerBound)
        let start = max(0, min(offset - limit / 3, line.count - limit))
        let from = line.index(line.startIndex, offsetBy: start)
        let to = line.index(from, offsetBy: limit)
        return (start > 0 ? "…" : "") + line[from..<to] + (to < line.endIndex ? "…" : "")
    }

    // MARK: - Browsing

    /// Entries (already newest first) split by calendar day, newest day first.
    static func dayGroups(_ entries: [ScreenshotTextEntry],
                          calendar: Calendar = .current) -> [(day: Date, entries: [ScreenshotTextEntry])] {
        var groups: [(day: Date, entries: [ScreenshotTextEntry])] = []
        for entry in entries {
            let day = calendar.startOfDay(for: entry.modified)
            if groups.last?.day == day { groups[groups.count - 1].entries.append(entry) }
            else { groups.append((day, [entry])) }
        }
        return groups
    }

    /// Where the selection lands after an arrow key in a grid of `columns`.
    static func moved(_ index: Int?, by step: Int, count: Int) -> Int? {
        guard count > 0 else { return nil }
        guard let index else { return 0 }
        return max(0, min(count - 1, index + step))
    }

    // MARK: - Find similar

    /// How the screenshot looks, as Vision's image fingerprint, archived.
    /// Read from a small copy: layout and colour survive, and it is fast.
    static func lookPrint(at url: URL) -> Data? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                  kCGImageSourceCreateThumbnailFromImageAlways: true,
                  kCGImageSourceCreateThumbnailWithTransform: true,
                  kCGImageSourceThumbnailMaxPixelSize: 512,
              ] as CFDictionary) else { return nil }
        let request = VNGenerateImageFeaturePrintRequest()
        do {
            try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        } catch {
            return nil
        }
        guard let print = request.results?.first as? VNFeaturePrintObservation else { return nil }
        return try? NSKeyedArchiver.archivedData(withRootObject: print, requiringSecureCoding: true)
    }

    static func unarchiveLook(_ data: Data) -> VNFeaturePrintObservation? {
        try? NSKeyedUnarchiver.unarchivedObject(ofClass: VNFeaturePrintObservation.self, from: data)
    }

    /// 0 for the same look; larger is less alike.
    static func lookDistance(_ a: VNFeaturePrintObservation, _ b: VNFeaturePrintObservation) -> Float? {
        var distance: Float = 0
        do { try a.computeDistance(&distance, to: b) } catch { return nil }
        return distance
    }

    // MARK: - Spotlight

    static let spotlightKeywords = "com.apple.metadata:kMDItemKeywords"
    /// Marks keywords Islet wrote, so it never touches ones it did not.
    static let spotlightMark = "com.aminemekki.islet.spotlight"

    /// The distinct words of the text (and the app it was taken in), for
    /// Spotlight to find the file by. Spotlight reads them from the file.
    static func spotlightWords(text: String, app: String?) -> [String] {
        var seen = Set<String>()
        var words: [String] = []
        for word in ([app ?? ""] + text.components(separatedBy: .whitespacesAndNewlines)) {
            let trimmed = word.trimmingCharacters(in: .punctuationCharacters.union(.symbols))
            guard trimmed.count >= 3, trimmed.count <= 40, seen.insert(trimmed.lowercased()).inserted else { continue }
            words.append(trimmed)
            if words.count == 400 { break }
        }
        return words
    }

    static func hasAttribute(_ name: String, at url: URL) -> Bool {
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return false }
            return getxattr(path, name, nil, 0, 0, XATTR_NOFOLLOW) >= 0
        }
    }

    /// Writes the words unless the file already has keywords of its own.
    static func tagForSpotlight(_ url: URL, words: [String]) {
        guard !words.isEmpty,
              hasAttribute(spotlightMark, at: url) || !hasAttribute(spotlightKeywords, at: url),
              let data = try? PropertyListSerialization.data(fromPropertyList: words, format: .binary, options: 0)
        else { return }
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return }
            _ = data.withUnsafeBytes { setxattr(path, spotlightKeywords, $0.baseAddress, data.count, 0, XATTR_NOFOLLOW) }
            _ = setxattr(path, spotlightMark, "1", 1, 0, XATTR_NOFOLLOW)
        }
    }

    /// Removes only keywords Islet wrote.
    static func untagForSpotlight(_ url: URL) {
        guard hasAttribute(spotlightMark, at: url) else { return }
        url.withUnsafeFileSystemRepresentation { path in
            guard let path else { return }
            removexattr(path, spotlightKeywords, XATTR_NOFOLLOW)
            removexattr(path, spotlightMark, XATTR_NOFOLLOW)
        }
    }

    // MARK: - Search by meaning

    /// Apple's on-device sentence model for the text's language (English
    /// when that language has none). Nothing is downloaded.
    static func embedding(for text: String) -> (NLEmbedding, NLLanguage)? {
        let language = NLLanguageRecognizer.dominantLanguage(for: text) ?? .english
        if let model = NLEmbedding.sentenceEmbedding(for: language) { return (model, language) }
        return NLEmbedding.sentenceEmbedding(for: .english).map { ($0, .english) }
    }

    /// Lines embedded per screenshot; the rest is mostly chrome and noise.
    static let meaningLines = 48

    /// One sentence vector per readable line, 8-bit, line after line.
    /// Search scores a screenshot by its best line: averaging every line of
    /// a busy capture made all of them look alike in tests on real captures.
    static func meaning(of text: String) -> (vectors: Data, language: String)? {
        let lines = text.split(separator: "\n").map(String.init)
            .filter { $0.split(separator: " ").count >= 2 }
            .prefix(meaningLines)
        guard !lines.isEmpty, let (model, language) = embedding(for: lines.joined(separator: " ")) else { return nil }
        var data = Data()
        for line in lines {
            guard let vector = model.vector(for: line), vector.count == model.dimension else { continue }
            data.append(contentsOf: quantized(normalized(vector.map(Float.init))))
        }
        return data.isEmpty ? nil : (data, language.rawValue)
    }

    static func queryVector(_ query: String, language: String) -> [Float]? {
        guard let model = NLEmbedding.sentenceEmbedding(for: NLLanguage(rawValue: language)),
              let vector = model.vector(for: query) else { return nil }
        return normalized(vector.map(Float.init))
    }

    static func dimension(for language: String) -> Int? {
        NLEmbedding.sentenceEmbedding(for: NLLanguage(rawValue: language))?.dimension
    }

    static func lines(from data: Data, dimension: Int) -> [[Float]] {
        guard dimension > 0 else { return [] }
        let bytes = [Int8](unsafeUninitializedCapacity: data.count) { buffer, count in
            count = data.copyBytes(to: buffer)
        }
        return stride(from: 0, to: bytes.count - dimension + 1, by: dimension).map {
            bytes[$0..<$0 + dimension].map { Float($0) / 127 }
        }
    }

    /// Every line minus the average line of the whole collection, so what
    /// all screenshots share (menus, toolbars) stops counting as a match.
    static func centered(_ vector: [Float], mean: [Float]) -> [Float] {
        guard vector.count == mean.count else { return vector }
        return normalized(zip(vector, mean).map { $0 - $1 })
    }

    static func mean(of vectors: [[Float]]) -> [Float]? {
        guard let first = vectors.first else { return nil }
        var sum = [Float](repeating: 0, count: first.count)
        for vector in vectors where vector.count == sum.count {
            for index in sum.indices { sum[index] += vector[index] }
        }
        return sum.map { $0 / Float(vectors.count) }
    }

    /// Cosine similarity of two normalized vectors, -1...1.
    static func similarity(_ a: [Float], _ b: [Float]) -> Float {
        guard a.count == b.count else { return -1 }
        var total: Float = 0
        for index in a.indices { total += a[index] * b[index] }
        return total
    }

    private static func quantized(_ vector: [Float]) -> [UInt8] {
        vector.map { UInt8(bitPattern: Int8(max(-127, min(127, ($0 * 127).rounded())))) }
    }

    private static func normalized(_ vector: [Float]) -> [Float] {
        let length = vector.reduce(0) { $0 + $1 * $1 }.squareRoot()
        return length > 0 ? vector.map { $0 / length } : vector
    }
}
