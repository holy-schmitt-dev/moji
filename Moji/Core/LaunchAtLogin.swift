//
//  LaunchAtLogin.swift
//  Moji
//

import Foundation

enum LoginItemStatus {
    case notRegistered
    case enabled
    case requiresApproval
    case notFound
}

/// The OS login item service. The app adapts SMAppService to this.
protocol LoginItemService {
    var status: LoginItemStatus { get }
    func register() throws
    func unregister() throws
}

/// Keeps the "Launch at login" preference and the OS login item in step.
/// The preference defaults to on for a first launch only; once the user
/// turns it off, nothing here turns it back on.
struct LaunchAtLogin {
    static let preferenceKey = "launchAtLogin"

    let defaults: UserDefaults
    let service: LoginItemService

    init(defaults: UserDefaults, service: LoginItemService) {
        self.defaults = defaults
        self.service = service
    }

    /// The stored preference, or on when nothing is stored yet.
    var isEnabled: Bool {
        defaults.object(forKey: Self.preferenceKey) as? Bool ?? true
    }

    /// Registered, or registered and waiting for the user's approval in System Settings.
    private var isRegistered: Bool {
        switch service.status {
        case .enabled, .requiresApproval: return true
        case .notRegistered, .notFound: return false
        }
    }

    /// Run at launch. Returns the resulting preference.
    @discardableResult
    func reconcile() -> Bool {
        setEnabled(isEnabled)
    }

    /// Stores the preference and registers or unregisters to match.
    /// If the OS call fails, the stored preference follows what the OS
    /// actually has. Returns the resulting preference.
    @discardableResult
    func setEnabled(_ enabled: Bool) -> Bool {
        do {
            if enabled, !isRegistered {
                try service.register()
            } else if !enabled, isRegistered {
                try service.unregister()
            }
            defaults.set(enabled, forKey: Self.preferenceKey)
        } catch {
            defaults.set(isRegistered, forKey: Self.preferenceKey)
        }
        return isEnabled
    }
}
