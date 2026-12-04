// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

/// The decisions of the screen-share guard, kept apart from the windows and
/// the Finder so they can be tested.
enum ScreenShareGuardSupport {
    /// True while another app is sharing or recording the screen and the
    /// guard is on. Main thread only.
    static var active = false

    static func isEnabled(in defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: DefaultsKey.screenShareGuardEnabled) as? Bool ?? true
    }

    static func hidesDesktopIcons(in defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: DefaultsKey.screenShareGuardHideDesktopIcons)
    }

    static func warns(in defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: DefaultsKey.screenShareGuardWarnings) as? Bool ?? true
    }

    /// A reading has to repeat before the guard changes state, so another
    /// app's single screenshot does not set it off.
    struct Debounce: Equatable {
        private(set) var active = false
        private var streak = 0

        mutating func update(watching: Bool) -> Bool {
            if watching == active {
                streak = 0
            } else {
                streak += 1
                if streak >= 2 {
                    active = watching
                    streak = 0
                }
            }
            return active
        }
    }

    struct Window: Equatable {
        let bundleID: String?
        let app: String
        let title: String
    }

    /// The apps, in order and once each, whose windows viewers should not
    /// see: a password manager, or a window whose title names a bank.
    static func sensitiveApps(in windows: [Window]) -> [String] {
        var names: [String] = []
        for window in windows where !names.contains(window.app) {
            if isPasswordManager(window.bundleID) || namesMoney(window.title) {
                names.append(window.app)
            }
        }
        return names
    }

    static func isPasswordManager(_ bundleID: String?) -> Bool {
        guard let id = bundleID?.lowercased() else { return false }
        return passwordManagers.contains { id.hasPrefix($0) }
    }

    // ponytail: a word list, so a bank with none of these words in its page
    // title is missed. A per-user list of sites is the upgrade.
    static func namesMoney(_ title: String) -> Bool {
        title.lowercased()
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .contains { moneyWords.contains(String($0)) }
    }

    private static let passwordManagers = [
        "com.1password.", "com.agilebits.onepassword", "com.bitwarden.desktop",
        "com.apple.passwords", "com.apple.keychainaccess", "com.lastpass.",
        "com.dashlane.", "org.keepassxc.keepassxc", "com.nordpass.", "me.proton.pass",
        "in.sinew.enpass",
    ]

    private static let moneyWords: Set<String> = [
        "bank", "banking", "banque", "banco", "banca", "sparkasse", "paypal", "revolut", "n26",
    ]
}
