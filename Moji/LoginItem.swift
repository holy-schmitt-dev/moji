//
//  LoginItem.swift
//  Moji
//

import ServiceManagement

/// The only app code that touches ServiceManagement.
struct MainAppLoginItem: LoginItemService {
    var status: LoginItemStatus {
        switch SMAppService.mainApp.status {
        case .enabled: return .enabled
        case .requiresApproval: return .requiresApproval
        case .notFound: return .notFound
        case .notRegistered: return .notRegistered
        @unknown default: return .notRegistered
        }
    }

    func register() throws {
        try SMAppService.mainApp.register()
    }

    func unregister() throws {
        try SMAppService.mainApp.unregister()
    }
}

extension LaunchAtLogin {
    static var app: LaunchAtLogin {
        LaunchAtLogin(defaults: .standard, service: MainAppLoginItem())
    }
}
