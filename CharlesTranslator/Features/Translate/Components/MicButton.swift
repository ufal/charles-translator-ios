import SwiftUI

/// The voice-input control: a circular Liquid Glass button that turns into a
/// prominent (accent-tinted) glass button while listening — the one tinted
/// control on screen, as the HIG asks for primary actions.
struct MicButton: View {
    let isListening: Bool
    var showsOnDeviceIndicator: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isListening ? "mic.fill" : "mic")
                .font(.system(size: 22, weight: .medium))
                .contentTransition(.symbolEffect(.replace))
                .symbolEffect(.breathe, isActive: isListening)
                .frame(width: 44, height: 44)
        }
        .modifier(MicButtonStyle(isListening: isListening))
        .buttonBorderShape(.circle)
        // The on-device dot sits on the button's edge, outside the glass shape,
        // so it reads as a badge rather than part of the symbol.
        .overlay(alignment: .bottomTrailing) {
            if showsOnDeviceIndicator {
                Circle()
                    .fill(Color.charlesBlue)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(.background, lineWidth: 2))
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel(isListening ? Text("Stop listening") : Text("Start voice input"))
        .animation(.smooth, value: isListening)
    }
}

private struct MicButtonStyle: ViewModifier {
    let isListening: Bool

    func body(content: Content) -> some View {
        if isListening {
            content.buttonStyle(.glassProminent)
        } else {
            content.buttonStyle(.glass)
        }
    }
}
