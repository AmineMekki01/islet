// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import SwiftUI

/// "Who's phoning home": the apps talking to the internet and their servers,
/// in the same cards and type as Settings.
struct NetworkActivityView: View {
    @ObservedObject private var service = NetworkActivityService.shared
    @ObservedObject private var l10n = L10n.shared
    @State private var filter = ""
    @State private var activeOnly = false
    @State private var expanded = Set<String>()

    private var text: NetworkActivityStrings { FeatureStrings.networkActivity(l10n.language) }

    private var visibleApps: [NetworkActivityService.App] {
        let query = filter.trimmingCharacters(in: .whitespaces).lowercased()
        return service.apps.compactMap { app in
            var app = app
            if activeOnly { app.servers = app.servers.filter(\.isActive) }
            if !query.isEmpty, !app.name.lowercased().contains(query) {
                app.servers = app.servers.filter {
                    $0.address.contains(query)
                        || ($0.hostname?.lowercased().contains(query) ?? false)
                        || ($0.owner?.lowercased().contains(query) ?? false)
                }
            }
            return app.servers.isEmpty ? nil : app
        }
    }

    var body: some View {
        let apps = visibleApps
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                summary(apps)
                controls
                if apps.isEmpty {
                    SettingsCard {
                        Text(service.hasSampled ? text.empty : text.loading)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 80)
                    }
                } else {
                    LazyVStack(spacing: 10) {
                        ForEach(apps) { app in appCard(app) }
                    }
                }
                Text(text.footnote)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(22)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .frame(minWidth: 560, idealWidth: 660, minHeight: 460, idealHeight: 620)
        .onAppear { service.startWatching() }
        .onDisappear { service.stopWatching() }
    }

    // MARK: - Header and summary

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text.windowTitle).font(.system(size: 22, weight: .bold))
            Text(text.subtitle)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func summary(_ apps: [NetworkActivityService.App]) -> some View {
        let servers = apps.reduce(0) { $0 + $1.servers.count }
        let down = apps.reduce(0) { $0 + $1.bytesIn }
        let up = apps.reduce(0) { $0 + $1.bytesOut }
        return HStack(spacing: 10) {
            statTile(symbol: "app.badge", label: text.appsLabel, value: "\(apps.count)")
            statTile(symbol: "server.rack", label: text.serversLabel, value: "\(servers)")
            statTile(symbol: "arrow.up.arrow.down", label: text.dataLabel,
                     value: "↓\(Self.bytes(down))  ↑\(Self.bytes(up))")
        }
    }

    private func statTile(symbol: String, label: String, value: String) -> some View {
        VStack(spacing: 6) {
            Label(label, systemImage: symbol)
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 20, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 10)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var controls: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(text.filterPlaceholder, text: $filter)
                    .textFieldStyle(.plain)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            Toggle(text.activeOnly, isOn: $activeOnly)
                .toggleStyle(.switch)
                .controlSize(.small)
            Button(text.clear) { service.clear() }
        }
    }

    // MARK: - App cards

    private func appCard(_ app: NetworkActivityService.App) -> some View {
        let isOpen = expanded.contains(app.id)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.snappy(duration: 0.2)) {
                    if isOpen { expanded.remove(app.id) } else { expanded.insert(app.id) }
                }
            } label: {
                HStack(spacing: 10) {
                    Image(nsImage: ResponsibleProcess.icon(for: app.pid, pointSize: 26))
                        .resizable()
                        .frame(width: 26, height: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.name).font(.headline).lineLimit(1)
                        Text(app.servers.count == 1 ? text.oneServer
                             : String(format: text.serversFormat, app.servers.count))
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 8)
                    bytes(app.bytesIn, app.bytesOut)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(isOpen ? 90 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isOpen {
                VStack(spacing: 0) {
                    ForEach(app.servers) { server in
                        Divider().padding(.leading, 36)
                        serverRow(server)
                    }
                }
                .padding(.top, 10)
            }
        }
        .padding(14)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .opacity(app.isActive ? 1 : 0.6)
    }

    private func serverRow(_ server: NetworkActivityService.Server) -> some View {
        let name = server.hostname ?? server.address
        return HStack(spacing: 10) {
            Circle()
                .fill(server.isActive ? Color.green : Color.secondary.opacity(0.35))
                .frame(width: 7, height: 7)
                .frame(width: 26)
                .help(server.isActive ? "" : text.earlier)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(name)
                        .font(.system(size: 12))
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .textSelection(.enabled)
                    if let owner = server.owner { ownerBadge(owner) }
                }
                Text("\(name == server.address ? "" : server.address + "  ·  ")\(server.proto.uppercased()) \(server.port)")
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            Spacer(minLength: 8)
            bytes(server.bytesIn, server.bytesOut)
        }
        .padding(.vertical, 7)
        .opacity(server.isActive ? 1 : 0.6)
    }

    private func ownerBadge(_ owner: String) -> some View {
        Text(owner)
            .font(.system(size: 9.5, weight: .semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.accentColor.opacity(0.14), in: Capsule())
            .foregroundStyle(Color.accentColor)
            .fixedSize()
    }

    private func bytes(_ down: Double, _ up: Double) -> some View {
        Text("↓\(Self.bytes(down))  ↑\(Self.bytes(up))")
            .font(.system(size: 11, weight: .medium))
            .monospacedDigit()
            .foregroundStyle(.secondary)
            .fixedSize()
    }

    private static func bytes(_ value: Double) -> String {
        MetricFormat.bytes(UInt64(max(0, value)))
    }
}
