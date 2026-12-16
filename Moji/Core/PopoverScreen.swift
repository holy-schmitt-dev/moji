//
//  PopoverScreen.swift
//  Moji
//

/// Which screen the menu shows.
enum PopoverScreen: Equatable {
    case main
    case message(PopoverMessage)

    /// `hotkeyAllowed` is the Accessibility permission. `usesServicesOnly` is
    /// the user's choice to go without it.
    static func resolve(
        isProcessing: Bool,
        failure: MojiFailure?,
        availability: ModelAvailability,
        hotkeyAllowed: Bool,
        usesServicesOnly: Bool
    ) -> PopoverScreen {
        if isProcessing { return .message(.working) }
        if let failure { return .message(.init(failure: failure)) }
        if case .unavailable(let reason) = availability { return .message(.init(reason: reason)) }
        if !hotkeyAllowed && !usesServicesOnly { return .message(.firstRun) }
        return .main
    }
}

enum PopoverMessage: CaseIterable, Equatable {
    case firstRun, working
    case modelError, noEmoji, timedOut
    case intelligenceOff, gettingReady, cannotRun, unavailable

    enum Face { case ready, adding, flat }
    enum Below { case steps, recent, deadEnd }

    init(reason: ModelAvailability.UnavailableReason) {
        switch reason {
        case .deviceNotEligible: self = .cannotRun
        case .appleIntelligenceNotEnabled: self = .intelligenceOff
        case .modelNotReady: self = .gettingReady
        case .unknown: self = .unavailable
        }
    }

    init(failure: MojiFailure) {
        switch failure {
        case .unavailable(let reason): self.init(reason: reason)
        case .modelError: self = .modelError
        case .noEmoji: self = .noEmoji
        case .timedOut: self = .timedOut
        }
    }

    /// The headline, one line each. The line at `highlighted` is selected.
    var headline: [String] {
        switch self {
        case .firstRun: return ["Let Moji", "copy and paste", "for you."]
        case .working: return ["Adding", "emojis", "to your text."]
        case .modelError, .noEmoji, .timedOut: return ["Your text", "didn't change."]
        case .intelligenceOff: return ["Apple", "Intelligence", "is off."]
        case .gettingReady: return ["The model is", "getting ready."]
        case .cannotRun: return ["This Mac", "can't run", "Moji."]
        case .unavailable: return ["The model", "isn't available", "right now."]
        }
    }

    var highlighted: Int { self == .intelligenceOff ? 2 : 1 }

    func detail(hotkeyAllowed: Bool) -> String {
        let retry = hotkeyAllowed ? "Press ⌥M to try again." : "Try again."
        switch self {
        case .firstRun:
            return "Moji copies the text you select and pastes it back with emojis. macOS calls this Accessibility. Turn it on for Moji."
        case .working: return "This happens on your Mac."
        case .modelError: return "The on-device model ran into a problem. \(retry)"
        case .noEmoji: return "The model didn't suggest any emojis. \(retry)"
        case .timedOut: return "The model took too long to answer. Try again."
        case .intelligenceOff: return "Moji uses it to pick emojis. Turn it on in System Settings."
        case .gettingReady: return "Try again in a few minutes."
        case .cannotRun: return "Moji picks emojis with Apple Intelligence, and this Mac doesn't support it."
        case .unavailable: return "Try again later."
        }
    }

    var face: Face {
        switch self {
        case .firstRun: return .ready
        case .working, .gettingReady: return .adding
        default: return .flat
        }
    }

    var below: Below {
        switch self {
        case .firstRun: return .steps
        case .cannotRun: return .deadEnd
        default: return .recent
        }
    }
}
