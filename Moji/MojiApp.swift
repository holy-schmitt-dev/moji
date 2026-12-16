//
//  MojiApp.swift
//  Moji
//

import SwiftUI
import AppKit

@main
struct MojiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("Moji", systemImage: "face.smiling") {
            MenuBarView()
        }
        .menuBarExtraStyle(.window)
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
