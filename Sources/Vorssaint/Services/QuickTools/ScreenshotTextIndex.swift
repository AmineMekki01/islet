// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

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
        UserDefaults.standard.set(enabled, forKey: DefaultsKey.screenshotSearchEnabled)
        if enabled { scanNow() } else { clear() }
    }

    func search(_ query: String) -> [ScreenshotTextEntry] {
        loadIfNeeded()
        return entries.filter { ScreenshotTextIndexSupport.matches($0, query: query) }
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
            let plan = ScreenshotTextIndexSupport.plan(existing: existing, onDisk: onDisk)
            DispatchQueue.main.async {
                guard let self, self.scan === token else { return }
                self.entries = Self.sorted(plan.keep)
                self.remaining = plan.read.count
                if plan.keep.count != existing.count { self.save() }
            }
            for (index, stamp) in plan.read.enumerated() {
                guard !token.isCancelled else { return }
                let text = autoreleasepool {
                    ScreenshotTextIndexSupport.recognizeText(at: URL(fileURLWithPath: stamp.path))
                }
                let entry = ScreenshotTextEntry(path: stamp.path, size: stamp.size,
                                                modified: stamp.modified, text: text ?? "")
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

    /// Forgets every read text and deletes the index file.
    func clear() {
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
