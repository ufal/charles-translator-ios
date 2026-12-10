import Foundation

/// Mirrors the `inputType` values both existing clients send, used for the
/// backend's own analytics of how text arrived (not surfaced to the user).
enum TranslationInputMethod: String, Sendable {
    case keyboard
    case voice
    case clipboard
    case history
    case swapLanguages = "swap-languages"
    case languageChanged = "language-changed"
    case translation
}

struct TranslationRequest: Sendable {
    let inputText: String
    let source: Language
    let target: Language
    let logInput: Bool
    let inputType: TranslationInputMethod
    let author: String?
}

struct TranslationResult: Sendable, Equatable {
    let segments: [String]

    /// The backend returns one segment per sentence. Line breaks from the input
    /// come back as a trailing `\n` on the segment that ends the line; sentences
    /// within a line carry no separator. Rejoin them with a space inside a line,
    /// keep the original line breaks, and drop the final line break.
    var joinedText: String {
        var text = ""
        for segment in segments {
            if let last = text.last, !last.isWhitespace {
                text.append(" ")
            }
            text.append(segment)
        }
        while let last = text.last, last.isWhitespace {
            text.removeLast()
        }
        return text
    }
}
