// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import AppKit
import QuickLook
import SwiftUI

/// Search screenshots by the text in them: a field, filter chips, then
/// matching captures grouped by day. Driven from the keyboard: the field
/// keeps focus while the arrows move a selection through the results.
struct ScreenshotSearchView: View {
    @ObservedObject private var index = ScreenshotTextIndex.shared
    @ObservedObject private var l10n = L10n.shared
    @State private var query = ""
    /// Set by Find Similar: the screenshot whose look-alikes are shown.
    @State private var similarTo: ScreenshotTextEntry?
    @State private var filter = Filter.all
    @State private var selection: String?
    @State private var previewURL: URL?
    @State private var gridWidth: CGFloat = 700
    @FocusState private var fieldFocused: Bool

    enum Filter: Hashable {
        case all, islet, mac, today, thisWeek
        case app(String)
    }

    private var text: ScreenshotSearchStrings { FeatureStrings.screenshotSearch(l10n.language) }
    private static let cardWidth: CGFloat = 190
    private static let spacing: CGFloat = 14
    private let columns = [GridItem(.adaptive(minimum: cardWidth, maximum: 260), spacing: spacing)]
    private var columnCount: Int { max(1, Int((gridWidth + Self.spacing) / (Self.cardWidth + Self.spacing))) }

    var body: some View {
        let shown = visibleEntries
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(text.windowTitle).font(.system(size: 22, weight: .bold))
                Text(text.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if index.isEnabled {
                searchField(shown)
                chips
                status
                results(shown)
                Text(text.keyboardHint)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.tertiary)
            } else {
                SettingsCard {
                    HStack {
                        Text(text.disabled).foregroundStyle(.secondary)
                        Spacer()
                        Button(text.enableButton) { index.setEnabled(true) }
                    }
                }
                Spacer()
            }
        }
        .padding(22)
        .frame(minWidth: 560, idealWidth: 760, minHeight: 460, idealHeight: 620, alignment: .topLeading)
        .quickLookPreview($previewURL, in: shown.map(\.url))
        .background(keyCommands(shown))
        .onAppear {
            index.scanNow()
            fieldFocused = true
        }
    }

    // MARK: - What is shown

    private var visibleEntries: [ScreenshotTextEntry] {
        let base = similarTo.map { index.similar(to: $0) } ?? index.search(query)
        let isletFolder = ScreenshotService.baseSaveFolder(create: false).standardizedFileURL.path + "/"
        let calendar = Calendar.current
        let now = Date()
        return base.filter { entry in
            switch filter {
            case .all: return true
            case .islet: return entry.path.hasPrefix(isletFolder)
            case .mac: return !entry.path.hasPrefix(isletFolder)
            case .today: return calendar.isDateInToday(entry.modified)
            case .thisWeek: return calendar.isDate(entry.modified, equalTo: now, toGranularity: .weekOfYear)
            case .app(let name): return entry.context?.app == name
            }
        }
    }

    /// Plain browsing reads as a timeline; a search or look-alikes are
    /// ranked, so they stay in one block.
    private func groups(_ shown: [ScreenshotTextEntry]) -> [(title: String?, entries: [ScreenshotTextEntry])] {
        guard query.trimmingCharacters(in: .whitespaces).isEmpty, similarTo == nil else { return [(nil, shown)] }
        let calendar = Calendar.current
        return ScreenshotTextIndexSupport.dayGroups(shown).map { group in
            let title: String
            if calendar.isDateInToday(group.day) { title = text.filterToday }
            else if calendar.isDateInYesterday(group.day) { title = text.groupYesterday }
            else { title = group.day.formatted(.dateTime.weekday(.wide).day().month(.wide).year()) }
            return (title, group.entries)
        }
    }

    /// The most captured apps first, at most six.
    private var appChips: [String] {
        let counts = Dictionary(grouping: index.entries.compactMap(\.context?.app), by: { $0 }).mapValues(\.count)
        return counts.sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }.prefix(6).map(\.key)
    }

    // MARK: - Pieces

    private func searchField(_ shown: [ScreenshotTextEntry]) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField(text.placeholder, text: $query)
                .textFieldStyle(.plain)
                .font(.system(size: 15))
                .focused($fieldFocused)
                .onChange(of: query) { _, _ in
                    similarTo = nil
                    selection = nil
                }
                .onKeyPress(.downArrow) { move(by: columnCount, in: shown) }
                .onKeyPress(.upArrow) { move(by: -columnCount, in: shown) }
                // Left, right and space edit the text while there is any.
                .onKeyPress(.rightArrow) { query.isEmpty ? move(by: 1, in: shown) : .ignored }
                .onKeyPress(.leftArrow) { query.isEmpty ? move(by: -1, in: shown) : .ignored }
                .onKeyPress(.space) {
                    guard query.isEmpty, let entry = selected(in: shown) else { return .ignored }
                    previewURL = entry.url
                    return .handled
                }
                .onSubmit {
                    if let entry = selected(in: shown) ?? shown.first { NSWorkspace.shared.open(entry.url) }
                }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                chip(text.filterAll, .all)
                chip(AppInfo.name, .islet)
                chip("macOS", .mac)
                chip(text.filterToday, .today)
                chip(text.filterThisWeek, .thisWeek)
                ForEach(appChips, id: \.self) { chip($0, .app($0)) }
            }
        }
    }

    private func chip(_ title: String, _ value: Filter) -> some View {
        let on = filter == value
        return Button {
            filter = on && value != .all ? .all : value
            selection = nil
        } label: {
            Text(title)
                .font(.system(size: 11.5, weight: on ? .semibold : .regular))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(on ? Color.accentColor.opacity(0.18) : Color.secondary.opacity(0.1), in: Capsule())
                .foregroundStyle(on ? Color.accentColor : Color.primary)
        }
        .buttonStyle(.plain)
    }

    private var status: some View {
        HStack(spacing: 6) {
            if index.remaining > 0 {
                ProgressView().controlSize(.small)
                Text(String(format: text.readingFormat, index.remaining))
            } else {
                Text(String(format: text.searchableFormat, index.entries.count))
            }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    @ViewBuilder
    private func results(_ shown: [ScreenshotTextEntry]) -> some View {
        if let similarTo {
            HStack(spacing: 8) {
                Label(String(format: text.similarToFormat, similarTo.url.lastPathComponent),
                      systemImage: "square.on.square")
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer()
                Button(text.backToSearch) { self.similarTo = nil }
            }
        }
        if shown.isEmpty {
            Text(index.entries.isEmpty ? text.empty : text.noMatches)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVGrid(columns: columns, spacing: Self.spacing, pinnedViews: [.sectionHeaders]) {
                        ForEach(Array(groups(Array(shown.prefix(400))).enumerated()), id: \.offset) { _, group in
                            Section {
                                ForEach(group.entries, id: \.path) { entry in
                                    card(entry).id(entry.path)
                                }
                            } header: {
                                if let title = group.title {
                                    Text(title)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.secondary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.vertical, 4)
                                        .background(.background)
                                }
                            }
                        }
                    }
                    .padding(.bottom, 8)
                    .background(GeometryReader { geometry in
                        Color.clear.onAppear { gridWidth = geometry.size.width }
                            .onChange(of: geometry.size.width) { _, width in gridWidth = width }
                    })
                }
                .onChange(of: selection) { _, path in
                    guard let path else { return }
                    withAnimation(.easeOut(duration: 0.15)) { proxy.scrollTo(path, anchor: nil) }
                }
            }
        }
    }

    private func card(_ entry: ScreenshotTextEntry) -> some View {
        ScreenshotSearchCard(entry: entry, query: similarTo == nil ? query : "", text: text,
                             related: similarTo == nil && index.isRelatedOnly(entry, query: query)
                                ? text.relatedBadge : nil,
                             isSelected: selection == entry.path,
                             select: { selection = entry.path },
                             findSimilar: { similarTo = entry; selection = nil },
                             copyImage: { Self.copyImage(entry) },
                             copyText: { Self.copyText(entry) })
    }

    // MARK: - Keyboard

    private func selected(in shown: [ScreenshotTextEntry]) -> ScreenshotTextEntry? {
        shown.first { $0.path == selection }
    }

    /// Moves through the results in the order they are drawn (day groups
    /// keep that order, they only add headers).
    private func move(by step: Int, in shown: [ScreenshotTextEntry]) -> KeyPress.Result {
        let ordered = Array(shown.prefix(400))
        let current = ordered.firstIndex { $0.path == selection }
        guard let next = ScreenshotTextIndexSupport.moved(current, by: step, count: ordered.count) else { return .ignored }
        selection = ordered[next].path
        return .handled
    }

    /// ⌘Y, ⌘⇧C and ⌥⌘C, as invisible buttons so they work with the field focused.
    private func keyCommands(_ shown: [ScreenshotTextEntry]) -> some View {
        let entry = selected(in: shown) ?? shown.first
        return ZStack {
            Button("") { previewURL = entry?.url }.keyboardShortcut("y", modifiers: .command)
            Button("") { entry.map(Self.copyText) }.keyboardShortcut("c", modifiers: [.command, .shift])
            Button("") { entry.map(Self.copyImage) }.keyboardShortcut("c", modifiers: [.command, .option])
        }
        .opacity(0)
        .accessibilityHidden(true)
    }

    private static func copyImage(_ entry: ScreenshotTextEntry) {
        guard let image = NSImage(contentsOf: entry.url) else { return }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.writeObjects([image])
    }

    private static func copyText(_ entry: ScreenshotTextEntry) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(entry.text, forType: .string)
    }
}

private struct ScreenshotSearchCard: View {
    let entry: ScreenshotTextEntry
    let query: String
    let text: ScreenshotSearchStrings
    let related: String?
    let isSelected: Bool
    let select: () -> Void
    let findSimilar: () -> Void
    let copyImage: () -> Void
    let copyText: () -> Void
    @State private var thumbnail: NSImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(.quaternary.opacity(0.5))
                if let thumbnail {
                    Image(nsImage: thumbnail).resizable().scaledToFit()
                }
            }
            .frame(height: 130)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            Text(entry.url.lastPathComponent)
                .font(.system(size: 11.5, weight: .medium))
                .lineLimit(1)
                .truncationMode(.middle)
            if let app = entry.context?.app {
                Text([app, entry.context?.title].compactMap { $0 }.joined(separator: " · "))
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Color.accentColor)
                    .lineLimit(1)
            }
            if let related {
                Label(related, systemImage: "sparkles")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
            } else if let snippet = ScreenshotTextIndexSupport.snippet(in: entry.text, query: query) {
                Text(snippet)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Text(entry.modified, format: .dateTime.day().month().year().hour().minute())
                .font(.system(size: 10.5))
                .foregroundStyle(.tertiary)
        }
        .padding(10)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(Color.accentColor, lineWidth: isSelected ? 2.5 : 0))
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { NSWorkspace.shared.open(entry.url) }
        .onTapGesture(count: 1, perform: select)
        .contextMenu {
            Button(text.findSimilar, action: findSimilar)
            Button(text.copyImage, action: copyImage)
            Button(text.copyText, action: copyText)
            Button(text.revealInFinder) { NSWorkspace.shared.activateFileViewerSelecting([entry.url]) }
        }
        .help(entry.path)
        .task(id: entry.path) {
            let url = entry.url
            thumbnail = await Task.detached(priority: .userInitiated) {
                Downsampler.thumbnail(at: url, maxPixelSize: 520)?.image
            }.value
        }
    }
}
