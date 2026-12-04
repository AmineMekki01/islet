// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import AppKit
import SwiftUI

/// Search screenshots by the text in them: a field, then matching captures
/// as thumbnails with the line that matched.
struct ScreenshotSearchView: View {
    @ObservedObject private var index = ScreenshotTextIndex.shared
    @ObservedObject private var l10n = L10n.shared
    @State private var query = ""
    @FocusState private var fieldFocused: Bool

    private var text: ScreenshotSearchStrings { FeatureStrings.screenshotSearch(l10n.language) }
    private let columns = [GridItem(.adaptive(minimum: 190, maximum: 260), spacing: 14)]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(text.windowTitle).font(.system(size: 22, weight: .bold))
                Text(text.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if index.isEnabled {
                searchField
                status
                results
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
        .onAppear {
            index.scanNow()
            fieldFocused = true
        }
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField(text.placeholder, text: $query)
                .textFieldStyle(.plain)
                .font(.system(size: 15))
                .focused($fieldFocused)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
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
    private var results: some View {
        let matches = index.search(query)
        if matches.isEmpty {
            Text(index.entries.isEmpty ? text.empty : text.noMatches)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(matches.prefix(300), id: \.path) { entry in
                        ScreenshotSearchCard(entry: entry, query: query, reveal: text.revealInFinder)
                    }
                }
                .padding(.bottom, 8)
            }
        }
    }
}

private struct ScreenshotSearchCard: View {
    let entry: ScreenshotTextEntry
    let query: String
    let reveal: String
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
            if let snippet = ScreenshotTextIndexSupport.snippet(in: entry.text, query: query) {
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
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { NSWorkspace.shared.open(entry.url) }
        .contextMenu {
            Button(reveal) { NSWorkspace.shared.activateFileViewerSelecting([entry.url]) }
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
