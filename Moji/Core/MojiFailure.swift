//
//  MojiFailure.swift
//  Moji
//

/// Whether Apple's on-device model can run. The app maps
/// `SystemLanguageModel.availability` onto this so the copy can be tested.
enum ModelAvailability: Equatable, Sendable {
    case available
    case unavailable(UnavailableReason)

    enum UnavailableReason: Equatable, Sendable {
        case deviceNotEligible
        case appleIntelligenceNotEnabled
        case modelNotReady
        case unknown

        var message: String {
            switch self {
            case .deviceNotEligible:
                return "This Mac can't run Apple Intelligence, so Moji can't add emojis."
            case .appleIntelligenceNotEnabled:
                return "Apple Intelligence is turned off. Turn it on in System Settings to use Moji."
            case .modelNotReady:
                return "The on-device model is still getting ready. Try again in a few minutes."
            case .unknown:
                return "The on-device model isn't available right now."
            }
        }
    }

    var message: String {
        switch self {
        case .available:
            return "On-device model ready"
        case .unavailable(let reason):
            return reason.message
        }
    }
}

/// Why a run left the user's text unchanged. Messages never include the text.
enum MojiFailure: Error, Equatable, Sendable {
    case unavailable(ModelAvailability.UnavailableReason)
    case modelError
    case noEmoji
    case timedOut

    var message: String {
        switch self {
        case .unavailable(let reason):
            return reason.message
        case .modelError:
            return "The on-device model ran into a problem. Your text wasn't changed."
        case .noEmoji:
            return "The model didn't suggest any emojis. Your text wasn't changed."
        case .timedOut:
            return "The model took too long to answer. Your text wasn't changed."
        }
    }
}
