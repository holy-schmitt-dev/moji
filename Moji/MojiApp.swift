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
        MenuBarExtra("Moji", systemImage: menuBarSymbol) {
            MenuBarView()
        }
        .menuBarExtraStyle(.window)
    }

    /// The menu bar icon shows a run in progress and a failed run while the
    /// menu is closed.
    private var menuBarSymbol: String {
        if status.isProcessing { return "hourglass" }
        if status.failure != nil { return "exclamationmark.triangle" }
        return "face.smiling"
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
