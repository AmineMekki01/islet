// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation
import ImageIO
import Vision

/// The text read from one screenshot, with the file stamp it was read from.
struct ScreenshotTextEntry: Codable, Equatable {
    let path: String
    let size: Int64
    let modified: Date
    var text: String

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
        let haystack = entry.text + "\n" + entry.url.lastPathComponent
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
}
