import SwiftUI
import UIKit

/// Menu-bar commands (iPadOS 26 menu bar; also the ⌘-hold shortcut overlay and
/// hardware-keyboard commands on any iPad or iPhone with a keyboard attached).
///
/// Translation itself is automatic (debounced as you type), so the menu offers
/// what a keyboard user can't otherwise reach quickly: swapping languages,
/// dictation, and acting on the current translation.
struct TranslatorCommands: Commands {
    let environment: AppEnvironment

    private var translate: TranslateViewModel { environment.translateViewModel }
    private var conversation: ConversationViewModel { environment.conversationViewModel }
    private var isOnTranslate: Bool { environment.selectedTab == .translate }
    private var isOnConversation: Bool { environment.selectedTab == .conversation }

    var body: some Commands {
        CommandMenu("Translate") {
            Button("Swap Languages", systemImage: "arrow.left.arrow.right") {
                translate.swapLanguages()
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])
            .disabled(!isOnTranslate)

            Button(
                translate.isListening ? "Stop Dictation" : "Start Dictation",
                systemImage: translate.isListening ? "mic.slash" : "mic"
            ) {
                Task { await translate.toggleMic() }
            }
            .keyboardShortcut("d", modifiers: [.command, .shift])
            .disabled(!isOnTranslate || !translate.isSpeechRecognitionSupported)

            Divider()

            Button("Copy Translation", systemImage: "doc.on.doc") {
                UIPasteboard.general.string = translate.outputText
            }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .disabled(!isOnTranslate || translate.outputText.isEmpty)

            Button("Speak Translation", systemImage: "speaker.wave.2") {
                translate.speakOutput()
            }
            .keyboardShortcut("r", modifiers: [.command, .shift])
            .disabled(!isOnTranslate || translate.outputText.isEmpty)

            Divider()

            Button("Clear Conversation", systemImage: "trash") {
                conversation.clear()
            }
            .keyboardShortcut("k", modifiers: [.command, .shift])
            .disabled(!isOnConversation || conversation.bubbles.isEmpty)
        }

        CommandGroup(before: .toolbar) {
            ForEach(AppTab.allCases) { tab in
                Button(tab.title, systemImage: tab.systemImage) {
                    environment.selectedTab = tab
                }
                .keyboardShortcut(tab.keyEquivalent, modifiers: .command)
            }
            Divider()
        }
    }
}
