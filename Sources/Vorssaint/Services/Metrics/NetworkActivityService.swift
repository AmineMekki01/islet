// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import AppKit
import Foundation

/// Which apps talk to which internet servers. Samples nettop only while a
/// window is watching, and keeps what it has seen since launch in memory;
/// nothing is written to disk or sent anywhere.
@MainActor
final class NetworkActivityService: ObservableObject {
    static let shared = NetworkActivityService()

    struct Server: Identifiable, Equatable {
        let id: String            // "tcp 1.2.3.4:443"
        let proto: String
        let address: String
        let port: Int
        var hostname: String?
        var bytesIn: Double
        var bytesOut: Double
        var isActive: Bool
        var lastSeen: Date
        var owner: String? { NetworkActivitySupport.owner(hostname: hostname, address: address) }
    }

    struct App: Identifiable, Equatable {
        let id: String            // display name; pids change, names don't
        var pid: pid_t
        var servers: [Server]
        var name: String { id }
        var isActive: Bool { servers.contains { $0.isActive } }
        var bytesIn: Double { servers.reduce(0) { $0 + $1.bytesIn } }
        var bytesOut: Double { servers.reduce(0) { $0 + $1.bytesOut } }
    }

    @Published private(set) var apps: [App] = []
    @Published private(set) var hasSampled = false

    static let sampleInterval: TimeInterval = 5
    /// ponytail: drops the oldest inactive servers past this; a long session
    /// with a browser open reaches a few hundred.
    static let maxServers = 2_000

    private var history: [String: App] = [:]
    private var hostnames: [String: String] = [:]
    private var resolving = Set<String>()
    private var watchers = 0
    private var timer: Timer?
    private var sampling = false
    private let sampleQueue = DispatchQueue(label: "com.aminemekki.islet.network-activity", qos: .utility)
    private let resolveQueue = DispatchQueue(label: "com.aminemekki.islet.network-activity.dns", qos: .utility)

    private init() {}

    func startWatching() {
        watchers += 1
        guard timer == nil else { return }
        sample()
        let timer = Timer(timeInterval: Self.sampleInterval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in self?.sample() }
        }
        timer.tolerance = 1
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stopWatching() {
        watchers = max(0, watchers - 1)
        guard watchers == 0 else { return }
        timer?.invalidate()
        timer = nil
    }

    func clear() {
        history = [:]
        publish()
    }

    private func sample() {
        guard !sampling else { return }
        sampling = true
        sampleQueue.async {
            let processes = NetworkActivitySupport.currentProcesses()
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.sampling = false
                guard let processes else { return }
                self.merge(processes, now: Date())
            }
        }
    }

    private func merge(_ processes: [NetworkActivityProcess], now: Date) {
        for key in history.keys {
            for index in history[key]!.servers.indices { history[key]!.servers[index].isActive = false }
        }
        for process in processes {
            let owner = ResponsibleProcess.owner(of: process.pid)
            let name = ResponsibleProcess.displayName(pid: owner, fallback: process.name)
            var app = history[name] ?? App(id: name, pid: owner, servers: [])
            app.pid = owner
            // Several sockets to one server count as that server once.
            var current: [String: Server] = [:]
            for connection in process.connections {
                let id = "\(connection.proto) \(connection.remoteAddress):\(connection.remotePort)"
                var server = current[id] ?? Server(id: id, proto: connection.proto,
                                                   address: connection.remoteAddress,
                                                   port: connection.remotePort,
                                                   hostname: hostnames[connection.remoteAddress],
                                                   bytesIn: 0, bytesOut: 0,
                                                   isActive: true, lastSeen: now)
                server.bytesIn += connection.bytesIn
                server.bytesOut += connection.bytesOut
                current[id] = server
            }
            for server in current.values {
                if let index = app.servers.firstIndex(where: { $0.id == server.id }) {
                    app.servers[index] = server
                } else {
                    app.servers.append(server)
                }
                resolve(server.address)
            }
            history[name] = app
        }
        trim()
        hasSampled = true
        publish()
    }

    private func trim() {
        let total = history.values.reduce(0) { $0 + $1.servers.count }
        guard total > Self.maxServers else { return }
        let stale = history.values.flatMap { app in app.servers.filter { !$0.isActive }.map { (app.id, $0) } }
            .sorted { $0.1.lastSeen < $1.1.lastSeen }
            .prefix(total - Self.maxServers)
        for (appID, server) in stale {
            history[appID]?.servers.removeAll { $0.id == server.id }
        }
        history = history.filter { !$0.value.servers.isEmpty }
    }

    private func resolve(_ address: String) {
        guard hostnames[address] == nil, !resolving.contains(address) else { return }
        resolving.insert(address)
        resolveQueue.async {
            let name = NetworkActivitySupport.hostname(for: address) ?? address
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.resolving.remove(address)
                self.hostnames[address] = name
                guard name != address else { return }
                for key in self.history.keys {
                    for index in self.history[key]!.servers.indices
                    where self.history[key]!.servers[index].address == address {
                        self.history[key]!.servers[index].hostname = name
                    }
                }
                self.publish()
            }
        }
    }

    private func publish() {
        apps = history.values.map { app in
            var app = app
            app.servers.sort {
                $0.isActive != $1.isActive ? $0.isActive : ($0.bytesIn + $0.bytesOut) > ($1.bytesIn + $1.bytesOut)
            }
            return app
        }
        .sorted {
            $0.isActive != $1.isActive ? $0.isActive : ($0.bytesIn + $0.bytesOut) > ($1.bytesIn + $1.bytesOut)
        }
    }
}
