// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation
import Vision

/// Makes the screenshot folder searchable by the text in each image. Every
/// file is read once, then only new or changed ones; searching only reads
/// the stored text. The index is text only, in the app's private folder.
@MainActor
final class ScreenshotTextIndex: ObservableObject {
    static let shared = ScreenshotTextIndex()

    /// Newest first.
    @Published private(set) var entries: [ScreenshotTextEntry] = []
    /// Files still waiting to be read in the current scan.
    @Published private(set) var remaining = 0

    private final class Cancellation: @unchecked Sendable {
        private let lock = NSLock()
        private var cancelled = false
        var isCancelled: Bool { lock.withLock { cancelled } }
        func cancel() { lock.withLock { cancelled = true } }
    }

    private var loaded = false
    private var scan: Cancellation?
    private var rescanRequested = false
    private var pendingScan: DispatchWorkItem?
    private let queue = DispatchQueue(label: "com.aminemekki.islet.screenshot-text", qos: .utility)

    private init() {}

    var isEnabled: Bool {
        AppFeature.screenshot.isAvailable
            && UserDefaults.standard.bool(forKey: DefaultsKey.screenshotSearchEnabled)
    }

    func setEnabled(_ enabled: Bool) {
        if !enabled { loadIfNeeded() }   // to know which files to take Spotlight keywords off
        UserDefaults.standard.set(enabled, forKey: DefaultsKey.screenshotSearchEnabled)
        if enabled { scanNow() } else { clear() }
        RecentCaptureService.shared.syncWithPreferences()
    }

    /// Screenshots containing every word first, newest first; then, for
    /// queries of real words, ones whose text is about the same thing.
    func search(_ query: String) -> [ScreenshotTextEntry] {
        loadIfNeeded()
        let exact = entries.filter { ScreenshotTextIndexSupport.matches($0, query: query) }
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 3, trimmed.contains(where: \.isLetter) else { return exact }
        let found = Set(exact.map(\.path))
        let prepared = preparedMeaning()
        var queryVectors: [String: [Float]?] = [:]
        var related: [(entry: ScreenshotTextEntry, score: Float)] = []
        for entry in entries where !found.contains(entry.path) {
            guard let language = entry.meaningLanguage, let lines = prepared.lines[entry.path],
                  let mean = prepared.means[language] else { continue }
            if queryVectors[language] == nil {
                queryVectors[language] = ScreenshotTextIndexSupport.queryVector(trimmed, language: language)
                    .map { ScreenshotTextIndexSupport.centered($0, mean: mean) }
            }
            guard let query = queryVectors[language] ?? nil else { continue }
            let score = lines.map { ScreenshotTextIndexSupport.similarity(query, $0) }.max() ?? -1
            if score >= Self.relatedThreshold { related.append((entry, score)) }
        }
        return exact + related.sorted { $0.score > $1.score }.prefix(40).map(\.entry)
    }

    /// Centered line vectors per screenshot and the average line per
    /// language, rebuilt only when the entries change.
    private var meaningCache: (entries: [ScreenshotTextEntry], lines: [String: [[Float]]], means: [String: [Float]])?

    private func preparedMeaning() -> (lines: [String: [[Float]]], means: [String: [Float]]) {
        if let cache = meaningCache, cache.entries == entries { return (cache.lines, cache.means) }
        var raw: [String: (language: String, lines: [[Float]])] = [:]
        var dimensions: [String: Int] = [:]
        for entry in entries {
            guard let data = entry.meaning, let language = entry.meaningLanguage, !language.isEmpty else { continue }
            if dimensions[language] == nil { dimensions[language] = ScreenshotTextIndexSupport.dimension(for: language) ?? 0 }
            raw[entry.path] = (language, ScreenshotTextIndexSupport.lines(from: data, dimension: dimensions[language] ?? 0))
        }
        var means: [String: [Float]] = [:]
        for language in Set(raw.values.map(\.language)) {
            means[language] = ScreenshotTextIndexSupport.mean(of: raw.values.filter { $0.language == language }.flatMap(\.lines))
        }
        var lines: [String: [[Float]]] = [:]
        for (path, value) in raw {
            guard let mean = means[value.language] else { continue }
            lines[path] = value.lines.map { ScreenshotTextIndexSupport.centered($0, mean: mean) }
        }
        meaningCache = (entries, lines, means)
        return (lines, means)
    }

    /// Best-line similarity after centering. On real captures the typical
    /// screenshot scored about 0.2 and true matches 0.38 and up.
    /// ponytail: one fixed cut-off; make it adaptive if results feel loose.
    static let relatedThreshold: Float = 0.36

    /// Screenshots that look like `entry`, closest first.
    func similar(to entry: ScreenshotTextEntry) -> [ScreenshotTextEntry] {
        let looks = preparedLooks()
        guard let target = looks[entry.path] else { return [] }
        return entries.compactMap { other -> (ScreenshotTextEntry, Float)? in
            guard other.path != entry.path, let look = looks[other.path],
                  let distance = ScreenshotTextIndexSupport.lookDistance(target, look),
                  distance <= Self.similarLookDistance else { return nil }
            return (other, distance)
        }
        .sorted { $0.1 < $1.1 }
        .prefix(40)
        .map(\.0)
    }

    /// On real captures a typical pair sat near 1.05 and captures of the
    /// same screen at 0.55-0.8.
    static let similarLookDistance: Float = 0.85

    private var lookCache: (entries: [ScreenshotTextEntry], looks: [String: VNFeaturePrintObservation])?

    private func preparedLooks() -> [String: VNFeaturePrintObservation] {
        if let cache = lookCache, cache.entries == entries { return cache.looks }
        var looks: [String: VNFeaturePrintObservation] = [:]
        for entry in entries {
            if let data = entry.look, !data.isEmpty, let look = ScreenshotTextIndexSupport.unarchiveLook(data) {
                looks[entry.path] = look
            }
        }
        lookCache = (entries, looks)
        return looks
    }

    /// Whether `entry` came from search by meaning rather than its words.
    func isRelatedOnly(_ entry: ScreenshotTextEntry, query: String) -> Bool {
        !ScreenshotTextIndexSupport.matches(entry, query: query)
    }

    /// Text, context and meaning of one file. Runs on the background queue.
    nonisolated static func read(_ stamp: ScreenshotFileStamp) -> ScreenshotTextEntry {
        let url = URL(fileURLWithPath: stamp.path)
        let text = autoreleasepool { ScreenshotTextIndexSupport.recognizeText(at: url) } ?? ""
        var entry = ScreenshotTextEntry(path: stamp.path, size: stamp.size, modified: stamp.modified, text: text,
                                        context: ScreenshotCaptureContext.read(from: url))
        addMeaning(to: &entry)
        entry.look = ScreenshotTextIndexSupport.lookPrint(at: url) ?? Data()
        tagForSpotlight(entry)
        return entry
    }

    nonisolated static func tagForSpotlight(_ entry: ScreenshotTextEntry) {
        ScreenshotTextIndexSupport.tagForSpotlight(
            entry.url, words: ScreenshotTextIndexSupport.spotlightWords(text: entry.text, app: entry.context?.app))
    }

    /// An empty language marks text with nothing to embed, so it is not retried.
    nonisolated static func addMeaning(to entry: inout ScreenshotTextEntry) {
        let meaning = ScreenshotTextIndexSupport.meaning(of: entry.text)
        entry.meaning = meaning?.vectors
        entry.meaningLanguage = meaning?.language ?? ""
    }

    /// Debounced, for bursts of saves.
    func scheduleScan(after delay: TimeInterval = 2) {
        pendingScan?.cancel()
        let item = DispatchWorkItem { [weak self] in
            Task { @MainActor [weak self] in self?.scanNow() }
        }
        pendingScan = item
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: item)
    }

    func scanNow() {
        guard isEnabled else { return }
        loadIfNeeded()
        guard scan == nil else {
            rescanRequested = true
            return
        }
        let token = Cancellation()
        scan = token
        let isletFolder = ScreenshotService.baseSaveFolder(create: false).standardizedFileURL
        let macFolder = ScreenshotTextIndexSupport.macScreenshotFolder(
            location: CFPreferencesCopyAppValue("location" as CFString, "com.apple.screencapture" as CFString) as? String,
            home: NSHomeDirectory()).standardizedFileURL
        let existing = entries
        queue.async { [weak self] in
            var onDisk = ScreenshotTextIndexSupport.listImages(in: isletFolder)
            if macFolder.path != isletFolder.path {
                let known = Set(onDisk.map(\.path))
                onDisk += ScreenshotTextIndexSupport.listImages(in: macFolder, onlyMacScreenshots: true)
                    .filter { !known.contains($0.path) }
            }
            var plan = ScreenshotTextIndexSupport.plan(existing: existing, onDisk: onDisk)
            // Entries indexed before search by meaning existed: their text is
            // already known, so only the vector is worked out.
            for index in plan.keep.indices {
                guard !token.isCancelled else { return }
                if plan.keep[index].meaningLanguage == nil { Self.addMeaning(to: &plan.keep[index]) }
                if plan.keep[index].look == nil {
                    plan.keep[index].look = ScreenshotTextIndexSupport.lookPrint(at: plan.keep[index].url) ?? Data()
                }
                if !ScreenshotTextIndexSupport.hasAttribute(ScreenshotTextIndexSupport.spotlightMark,
                                                            at: plan.keep[index].url) {
                    Self.tagForSpotlight(plan.keep[index])
                }
            }
            let keep = plan.keep
            DispatchQueue.main.async {
                guard let self, self.scan === token else { return }
                self.entries = Self.sorted(keep)
                self.remaining = plan.read.count
                if keep != existing { self.save() }
            }
            for (index, stamp) in plan.read.enumerated() {
                guard !token.isCancelled else { return }
                let entry = Self.read(stamp)
                let checkpoint = index % 10 == 9
                DispatchQueue.main.async {
                    guard let self, self.scan === token else { return }
                    self.entries.removeAll { $0.path == entry.path }
                    self.entries = Self.sorted(self.entries + [entry])
                    self.remaining = max(0, self.remaining - 1)
                    if checkpoint { self.save() }
                }
            }
            DispatchQueue.main.async {
                guard let self, self.scan === token else { return }
                self.scan = nil
                self.remaining = 0
                self.save()
                if self.rescanRequested {
                    self.rescanRequested = false
                    self.scanNow()
                }
            }
        }
    }

    /// Forgets every read text, deletes the index file and takes the
    /// Spotlight keywords Islet added back off the screenshots.
    func clear() {
        let urls = entries.map(\.url)
        queue.async { urls.forEach(ScreenshotTextIndexSupport.untagForSpotlight) }
        scan?.cancel()
        scan = nil
        rescanRequested = false
        entries = []
        remaining = 0
        if let file = Self.fileURL { try? FileManager.default.removeItem(at: file) }
    }

    private static func sorted(_ entries: [ScreenshotTextEntry]) -> [ScreenshotTextEntry] {
        entries.sorted { $0.modified > $1.modified }
    }

    private static var fileURL: URL? {
        PrivateFileStore.containerURL?.appendingPathComponent("ScreenshotTextIndex.json", isDirectory: false)
    }

    private func loadIfNeeded() {
        guard !loaded else { return }
        loaded = true
        guard isEnabled, let file = Self.fileURL, let data = try? Data(contentsOf: file),
              let stored = try? JSONDecoder().decode([ScreenshotTextEntry].self, from: data) else { return }
        entries = Self.sorted(stored)
    }

    private func save() {
        guard let container = PrivateFileStore.containerURL, let file = Self.fileURL,
              PrivateFileStore.createDirectory(at: container),
              let data = try? JSONEncoder().encode(entries) else { return }
        PrivateFileStore.write(data, to: file)
    }
}
