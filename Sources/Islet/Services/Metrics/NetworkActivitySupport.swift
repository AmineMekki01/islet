// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Darwin
import Foundation

/// One socket of one process, as nettop reports it. Bytes are the totals
/// since the socket opened.
struct NetworkActivityConnection: Equatable {
    let proto: String       // "tcp" or "udp"
    let remoteAddress: String
    let remotePort: Int
    let state: String
    let bytesIn: Double
    let bytesOut: Double
}

struct NetworkActivityProcess: Equatable {
    let pid: pid_t
    let name: String
    let connections: [NetworkActivityConnection]
}

/// Reads which internet servers each process is talking to, from nettop's
/// per-socket mode. nettop ships with macOS and needs no permission; nothing
/// here contacts the network.
enum NetworkActivitySupport {
    static let nettopArguments = [
        "-n", "-x",
        "-t", "external",
        "-J", "state,bytes_in,bytes_out",
        "-L", "1",
    ]

    /// nil when nettop fails or times out, so callers keep what they had.
    static func currentProcesses(timeout: TimeInterval = 5) -> [NetworkActivityProcess]? {
        let result = BoundedProcessRunner.run("/usr/bin/nettop", nettopArguments,
                                              timeout: timeout,
                                              maxOutputBytes: 8 * 1024 * 1024)
        guard !result.timedOut, result.status == 0, !result.output.isEmpty else { return nil }
        return parse(String(decoding: result.output, as: UTF8.self))
    }

    /// Process rows ("Name.pid,,in,out,") open a group; socket rows
    /// ("tcp4 local<->remote,state,in,out,") belong to the last process.
    /// Only sockets whose remote end is on the internet are kept.
    static func parse(_ output: String) -> [NetworkActivityProcess] {
        var processes: [NetworkActivityProcess] = []
        var current: (pid: pid_t, name: String)?
        var connections: [NetworkActivityConnection] = []

        func flush() {
            if let current, !connections.isEmpty {
                processes.append(NetworkActivityProcess(pid: current.pid, name: current.name,
                                                        connections: connections))
            }
            connections = []
        }

        for rawLine in output.split(separator: "\n", omittingEmptySubsequences: true) {
            var columns = NetworkProcessSupport.csvColumns(in: String(rawLine))
            // Logging mode may lead every row with a timestamp column.
            if let first = columns.first, first == "time" || isTimestamp(first) { columns.removeFirst() }
            guard columns.count >= 4, !columns[0].isEmpty else { continue }
            if isSocketRow(columns[0]) {
                if current != nil, let connection = connection(from: columns) {
                    connections.append(connection)
                }
            } else if let process = processNameAndPID(columns[0]) {
                flush()
                current = process
            }
        }
        flush()
        return processes
    }

    /// "22:07:25.367358"
    static func isTimestamp(_ value: String) -> Bool {
        value.range(of: #"^\d{1,2}:\d{2}:\d{2}(\.\d+)?$"#, options: .regularExpression) != nil
    }

    static func isSocketRow(_ first: String) -> Bool {
        ["tcp4 ", "tcp6 ", "udp4 ", "udp6 "].contains { first.hasPrefix($0) }
    }

    static func connection(from columns: [String]) -> NetworkActivityConnection? {
        let socket = columns[0]
        guard isSocketRow(socket) else { return nil }
        let proto = String(socket.prefix(3))
        let endpoints = socket.dropFirst(5).components(separatedBy: "<->")
        guard endpoints.count == 2,
              let remote = splitEndpoint(endpoints[1], ipv6: socket.dropFirst(3).hasPrefix("6")),
              isInternetAddress(remote.address)
        else { return nil }
        return NetworkActivityConnection(proto: proto,
                                         remoteAddress: remote.address,
                                         remotePort: remote.port,
                                         state: columns[1],
                                         bytesIn: Double(columns[2]) ?? 0,
                                         bytesOut: Double(columns[3]) ?? 0)
    }

    /// nettop writes IPv4 as "1.2.3.4:443" and IPv6 as "2a00::1.443".
    static func splitEndpoint(_ raw: String, ipv6: Bool) -> (address: String, port: Int)? {
        let separator: Character = ipv6 ? "." : ":"
        guard let cut = raw.lastIndex(of: separator),
              let port = Int(raw[raw.index(after: cut)...]) else { return nil }
        var address = String(raw[..<cut])
        if let zone = address.firstIndex(of: "%") { address = String(address[..<zone]) }
        return address.isEmpty ? nil : (address, port)
    }

    private static func processNameAndPID(_ raw: String) -> (pid: pid_t, name: String)? {
        guard let dot = raw.lastIndex(of: "."),
              let pid = pid_t(raw[raw.index(after: dot)...]) else { return nil }
        let name = raw[..<dot].trimmingCharacters(in: .whitespaces)
        return (pid, name.isEmpty ? "pid \(pid)" : name)
    }

    /// False for loopback, private, link-local, carrier-grade NAT, multicast
    /// and unspecified addresses: those never leave this Mac's network.
    static func isInternetAddress(_ address: String) -> Bool {
        var v4 = in_addr()
        if inet_pton(AF_INET, address, &v4) == 1 {
            let ip = UInt32(bigEndian: v4.s_addr)
            let a = ip >> 24, b = (ip >> 16) & 0xff
            return !(a == 0 || a == 10 || a == 127 || a >= 224
                     || (a == 169 && b == 254)
                     || (a == 172 && (16...31).contains(b))
                     || (a == 192 && b == 168)
                     || (a == 100 && (64...127).contains(b)))
        }
        var v6 = in6_addr()
        guard inet_pton(AF_INET6, address, &v6) == 1 else { return false }
        let bytes = withUnsafeBytes(of: v6) { Array($0) }
        if bytes.allSatisfy({ $0 == 0 }) { return false }                    // ::
        if bytes[0..<15].allSatisfy({ $0 == 0 }) && bytes[15] == 1 { return false } // ::1
        if bytes[0] == 0xff { return false }                                 // multicast
        if bytes[0] == 0xfe && bytes[1] & 0xc0 == 0x80 { return false }      // fe80::/10
        if bytes[0] & 0xfe == 0xfc { return false }                          // fc00::/7
        if bytes[0..<10].allSatisfy({ $0 == 0 }) && bytes[10] == 0xff && bytes[11] == 0xff {
            return isInternetAddress("\(bytes[12]).\(bytes[13]).\(bytes[14]).\(bytes[15])") // ::ffff:v4
        }
        return true
    }

    /// Well-known companies behind a server, from its reverse-DNS name (or,
    /// for networks that publish none, its address block). Offline, no lookup.
    /// ponytail: a hand-kept list; add suffixes as unknown names show up.
    static let ownerSuffixes: [(owner: String, suffixes: [String])] = [
        ("Apple", ["apple.com", "icloud.com", "aaplimg.com", "apple-dns.net", "cdn-apple.com",
                   "mzstatic.com", "icloud-content.com"]),
        ("Google", ["1e100.net", "googleusercontent.com", "google.com", "googleapis.com",
                    "gstatic.com", "googlevideo.com", "youtube.com", "ytimg.com"]),
        ("Amazon CloudFront", ["cloudfront.net"]),
        ("Amazon AWS", ["amazonaws.com", "aws.com", "awsglobalaccelerator.com"]),
        ("Cloudflare", ["cloudflare.com", "cloudflare.net"]),
        ("Microsoft", ["microsoft.com", "msedge.net", "azure.com", "windows.net", "live.com",
                       "office.com", "office.net", "trafficmanager.net", "azureedge.net"]),
        ("Akamai", ["akamaitechnologies.com", "akamaiedge.net", "akamai.net", "akamaized.net"]),
        ("Fastly", ["fastly.net", "fastlylb.net"]),
        ("Meta", ["facebook.com", "fbcdn.net", "whatsapp.net", "instagram.com"]),
        ("Netflix", ["netflix.com", "nflxvideo.net", "nflximg.net"]),
        ("GitHub", ["github.com", "githubusercontent.com"]),
    ]

    static func owner(hostname: String?, address: String) -> String? {
        if let host = hostname?.lowercased() {
            for entry in ownerSuffixes
            where entry.suffixes.contains(where: { host == $0 || host.hasSuffix("." + $0) }) {
                return entry.owner
            }
        }
        var v4 = in_addr()
        guard inet_pton(AF_INET, address, &v4) == 1 else { return nil }
        let ip = UInt32(bigEndian: v4.s_addr)
        if ip >> 24 == 17 { return "Apple" }                           // 17.0.0.0/8
        if ip >> 19 == (104 << 5 | 16 >> 3) || ip >> 19 == (172 << 5 | 64 >> 3) {
            return "Cloudflare"                                         // 104.16/13, 172.64/13
        }
        return nil
    }

    /// Reverse DNS through the system resolver; nil when the address has no name.
    static func hostname(for address: String) -> String? {
        var hints = addrinfo(ai_flags: AI_NUMERICHOST, ai_family: AF_UNSPEC, ai_socktype: 0,
                             ai_protocol: 0, ai_addrlen: 0, ai_canonname: nil, ai_addr: nil, ai_next: nil)
        var info: UnsafeMutablePointer<addrinfo>?
        guard getaddrinfo(address, nil, &hints, &info) == 0, let info else { return nil }
        defer { freeaddrinfo(info) }
        var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        guard getnameinfo(info.pointee.ai_addr, info.pointee.ai_addrlen,
                          &host, socklen_t(host.count), nil, 0, NI_NAMEREQD) == 0 else { return nil }
        let name = String(cString: host)
        return name.isEmpty ? nil : name
    }
}
