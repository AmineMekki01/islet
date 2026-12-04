// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import AppKit
import SwiftUI

/// While another app shares or records the screen: Islet's panels (the
/// island, clipboard history, scratchpad, command bar) stay out of the
/// picture, the desktop icons can hide, and a visible password manager or
/// bank window raises a warning.
final class ScreenShareGuard {
    static let shared = ScreenShareGuard()

    private typealias WatcherCheck = @convention(c) () -> Bool
    /// The window server's own "somebody is capturing the screen" flag. It is
    /// not public; where it is missing the guard simply never turns on.
    private static let watcherPresent: WatcherCheck? = {
        guard let handle = dlopen("/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics", RTLD_NOW),
              let symbol = dlsym(handle, "CGSIsScreenWatcherPresent") else { return nil }
        return unsafeBitCast(symbol, to: WatcherCheck.self)
    }()

    private var timer: Timer?
    private var debounce = ScreenShareGuardSupport.Debounce()
    /// Panels taken out of captures, with what they were set to before.
    private let hiddenPanels = NSMapTable<NSWindow, NSNumber>.weakToStrongObjects()
    /// Stays up for as long as a sensitive window is on screen. Only the
    /// person sees it: it is one of the panels kept out of captures.
    private var warningPanel: NSPanel?
    private var warnedNames: [String] = []

    func start() {
        guard timer == nil, Self.watcherPresent != nil else { return }
        restoreDesktopIconsIfNeeded()
        // ponytail: polled once a second; the window server posts no public
        // notice when a capture starts.
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func tick() {
        // Islet's own recording is the person's doing, not a share to guard.
        let watching = ScreenShareGuardSupport.isEnabled()
            && Self.watcherPresent?() == true
            && !ScreenRecorderService.shared.isRecording
        let wasActive = ScreenShareGuardSupport.active
        let active = debounce.update(watching: watching)
        if active != wasActive {
            ScreenShareGuardSupport.active = active
            active ? begin() : end()
        }
        guard active else { return }
        updateWarning()
        hidePanels()
    }

    private func begin() {
        let strings = FeatureStrings.screenShareGuard(L10n.shared.language)
        if ScreenShareGuardSupport.hidesDesktopIcons(), QuickTogglesService.shared.desktopIconsShown {
            UserDefaults.standard.set(true, forKey: DefaultsKey.screenShareGuardHidIcons)
            QuickTogglesService.shared.setDesktopIcons(shown: false)
        }
        QuickToolHUD.show(icon: "eye.slash", message: strings.started, showsFullMessage: true)
        hidePanels()
    }

    private func end() {
        for panel in hiddenPanels.keyEnumerator().compactMap({ $0 as? NSWindow }) {
            if let before = hiddenPanels.object(forKey: panel),
               let type = NSWindow.SharingType(rawValue: before.uintValue) {
                panel.sharingType = type
            }
        }
        hiddenPanels.removeAllObjects()
        showWarning(for: [])
        restoreDesktopIconsIfNeeded()
        QuickToolHUD.show(icon: "eye", message: FeatureStrings.screenShareGuard(L10n.shared.language).ended)
    }

    /// Runs every second while sharing, so a panel opened mid-share is
    /// covered too.
    private func hidePanels() {
        for case let panel as NSPanel in NSApp.windows where panel.sharingType != .none {
            hiddenPanels.setObject(NSNumber(value: panel.sharingType.rawValue), forKey: panel)
            panel.sharingType = .none
        }
    }

    /// The mark outlives a crash or quit, so icons hidden for a share always
    /// come back.
    private func restoreDesktopIconsIfNeeded() {
        guard UserDefaults.standard.bool(forKey: DefaultsKey.screenShareGuardHidIcons) else { return }
        UserDefaults.standard.removeObject(forKey: DefaultsKey.screenShareGuardHidIcons)
        QuickTogglesService.shared.setDesktopIcons(shown: true)
    }

    private func updateWarning() {
        let names = ScreenShareGuardSupport.warns()
            ? ScreenShareGuardSupport.sensitiveApps(in: Self.visibleWindows()) : []
        showWarning(for: names)
    }

    private func showWarning(for names: [String]) {
        guard names != warnedNames else { return }
        warnedNames = names
        guard !names.isEmpty else {
            warningPanel?.orderOut(nil)
            return
        }
        let format = FeatureStrings.screenShareGuard(L10n.shared.language).visibleFormat
        let message = String(format: format, names.joined(separator: ", "))
        let content = HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
            Text(message).font(.system(size: 12, weight: .semibold)).lineLimit(2)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .frame(maxWidth: 420)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

        let panel = warningPanel ?? {
            let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                                backing: .buffered, defer: false)
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.level = .statusBar
            panel.ignoresMouseEvents = true
            panel.sharingType = .none
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            warningPanel = panel
            return panel
        }()
        let host = NSHostingController(rootView: content)
        let size = host.view.fittingSize
        panel.contentViewController = host
        // Below where Islet's short messages appear, so neither covers the other.
        let frame = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
        panel.setFrame(NSRect(x: frame.midX - size.width / 2, y: frame.maxY - size.height - 76,
                              width: size.width, height: size.height), display: true)
        panel.orderFrontRegardless()
    }

    private static func visibleWindows() -> [ScreenShareGuardSupport.Window] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
        let ownPID = ProcessInfo.processInfo.processIdentifier
        return list.compactMap { info in
            guard (info[kCGWindowLayer as String] as? Int) == 0,
                  let pid = info[kCGWindowOwnerPID as String] as? pid_t, pid != ownPID
            else { return nil }
            let app = NSRunningApplication(processIdentifier: pid)
            return .init(bundleID: app?.bundleIdentifier,
                         app: app?.localizedName ?? info[kCGWindowOwnerName as String] as? String ?? "",
                         title: info[kCGWindowName as String] as? String ?? "")
        }
    }
}
