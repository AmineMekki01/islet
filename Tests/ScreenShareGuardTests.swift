// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import Foundation

/// The guard must not react to one stray reading, must keep the island out
/// of a share, and must name the windows viewers should not see.
enum ScreenShareGuardTests {
    static func run(_ suite: TestSuite) {
        typealias Support = ScreenShareGuardSupport

        var debounce = Support.Debounce()
        suite.expect(!debounce.update(watching: true) && debounce.update(watching: true),
                     "the guard turns on at the second reading in a row, not the first")
        suite.expect(debounce.update(watching: false) && debounce.update(watching: true),
                     "one reading without a capture does not turn the guard off")
        suite.expect(debounce.update(watching: false) && !debounce.update(watching: false),
                     "the guard turns off once the capture is gone twice in a row")

        let windows = [
            Support.Window(bundleID: "com.apple.Safari", app: "Safari", title: "Swift documentation"),
            Support.Window(bundleID: "com.1password.1password", app: "1Password", title: ""),
            Support.Window(bundleID: "com.1password.1password", app: "1Password", title: "Vault"),
            Support.Window(bundleID: "com.google.Chrome", app: "Chrome", title: "Accounts - My Bank"),
        ]
        suite.expect(Support.sensitiveApps(in: windows) == ["1Password", "Chrome"],
                     "a password manager and a bank page are named once each; other windows are not")
        suite.expect(!Support.namesMoney("Riverbank walks, otherwise known as embankments"),
                     "a word that only contains bank is not a bank")
        suite.expect(Support.isPasswordManager("com.apple.Passwords") && !Support.isPasswordManager(nil),
                     "Apple's Passwords app counts as a password manager")

        let wasActive = Support.active
        Support.active = true
        let hidden = !NotchSupport.showsInCaptures()
        Support.active = wasActive
        suite.expect(hidden, "the island stays out of captures while the guard is on")

        for language in AppLanguage.allCases {
            let text = FeatureStrings.screenShareGuard(language)
            suite.expect([text.title, text.caption, text.warn, text.hideIcons, text.hideIconsCaption,
                          text.started, text.ended].allSatisfy { !$0.isEmpty }
                            && text.visibleFormat.components(separatedBy: "%@").count == 2,
                         "screen-share guard texts are complete in \(language.rawValue)")
        }
    }
}
