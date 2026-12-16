//
//  AppVersion.swift
//  Moji
//

import Foundation

enum AppVersion {
    /// "v" plus CFBundleShortVersionString, or nil when the bundle has none.
    static func label(infoDictionary: [String: Any]?) -> String? {
        guard let version = infoDictionary?["CFBundleShortVersionString"] as? String,
              !version.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        return "v\(version)"
    }
}
