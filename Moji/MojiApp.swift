//
//  MojiApp.swift
//  Moji
//

import SwiftUI
import AppKit

@main
struct MojiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var status = MojiStatus.shared

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
        } label: {
            Image(nsImage: MojiFace.menuBarImage(menuBarFace))
                .accessibilityLabel(menuBarLabel)
        }
        .menuBarExtraStyle(.window)
    }

    /// The menu bar face shows a run in progress and a failed run while the
    /// menu is closed.
    private var menuBarFace: PopoverMessage.Face {
        if status.isProcessing { return .adding }
        if status.failure != nil { return .flat }
        return .ready
    }

    private var menuBarLabel: String {
        if status.isProcessing { return "Moji, adding emojis" }
        if let failure = status.failure { return "Moji. \(failure.message)" }
        return "Moji"
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var serviceProvider: ServiceProvider?

    func applicationDidFinishLaunching(_ notification: Notification) {
        serviceProvider = ServiceProvider()
        NSApp.servicesProvider = serviceProvider
        NSUpdateDynamicServices()

        HotkeyManager.shared.register()
        requestAccessibilityPermission()
        LaunchAtLogin.app.reconcile()
    }

    func applicationWillTerminate(_ notification: Notification) {
        HotkeyManager.shared.unregister()
    }

    private func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
}
