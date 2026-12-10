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

/// The mic as a standard toolbar item, so the system decides where it lives
/// (bottom toolbar, or the vertical control rail on iPhone Duo) and gives it
/// the toolbar's Liquid Glass. While listening it switches to the prominent
/// (accent-tinted) style, like a Done button.
struct MicToolbarButton: View {
    let isListening: Bool
    var showsOnDeviceIndicator: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label {
                Text(isListening ? "Stop listening" : "Start voice input")
            } icon: {
                Image(systemName: isListening ? "mic.fill" : "mic")
                    .contentTransition(.symbolEffect(.replace))
                    .symbolEffect(.breathe, isActive: isListening)
                    .overlay(alignment: .bottomTrailing) {
                        if showsOnDeviceIndicator {
                            Circle()
                                .fill(Color.charlesBlue)
                                .frame(width: 7, height: 7)
                                .offset(x: 4, y: 2)
                                .accessibilityHidden(true)
                        }
                    }
            }
        }
        .modifier(MicToolbarButtonStyle(isListening: isListening))
    }
}

private struct MicToolbarButtonStyle: ViewModifier {
    let isListening: Bool

    func body(content: Content) -> some View {
        if isListening {
            content.buttonStyle(.borderedProminent)
        } else {
            content
        }
    }
}

extension View {
    /// On iOS 27.1+, when the tab bar and toolbar share a cramped vertical rail
    /// (iPhone Duo), keep the toolbar's actions and minimize the tab bar —
    /// the HIG's guidance for task-oriented screens. No effect on iOS 26.
    @ViewBuilder
    func prefersToolbarItemsWhenCompressed() -> some View {
        if #available(iOS 27.1, *) {
            toolbarVerticalCompressionBehavior(.prefersToolbarItems)
        } else {
            self
        }
    }
}
