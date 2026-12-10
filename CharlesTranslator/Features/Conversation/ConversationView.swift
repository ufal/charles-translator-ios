import SwiftUI

struct ConversationView: View {
    @Environment(AppEnvironment.self) private var appEnvironment

    private var viewModel: ConversationViewModel { appEnvironment.conversationViewModel }

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.bubbles.isEmpty {
                ContentUnavailableView(
                    "Tap a microphone to start a conversation",
                    systemImage: "bubble.left.and.bubble.right"
                )
                .frame(maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(viewModel.bubbles) { bubble in
                                ConversationBubbleView(bubble: bubble, showsLanguageLabel: viewModel.showsLanguageLabels)
                                    .id(bubble.id)
                            }
                        }
                        .padding()
                        // On wide iPad windows keep the two sides of the
                        // conversation within a readable column.
                        .frame(maxWidth: ReadableWidth.maximum)
                        .frame(maxWidth: .infinity)
                    }
                    .onChange(of: viewModel.bubbles.count) {
                        if let last = viewModel.bubbles.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }
            }
        }
        .safeAreaBar(edge: .bottom) {
            VStack(spacing: 8) {
                if let errorMessage = viewModel.errorMessage {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                }
                actionsRow
            }
        }
        .navigationTitle("Conversation")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Clear", role: .destructive) { viewModel.clear() }
                    .disabled(viewModel.bubbles.isEmpty)
            }
        }
        .onDisappear {
            viewModel.stopListeningIfNeeded()
        }
    }

    /// One mic per speaker, in the Liquid Glass layer at the bottom of the
    /// screen: the left side speaks Czech, the right side the chosen language.
    private var actionsRow: some View {
        GlassEffectContainer(spacing: 24) {
            HStack(alignment: .top) {
                VStack(spacing: 6) {
                    MicButton(isListening: viewModel.activeSide == .left) {
                        Task { await viewModel.toggleMic(.left) }
                    }
                    Text(viewModel.leftLanguage.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(spacing: 6) {
                    MicButton(isListening: viewModel.activeSide == .right) {
                        Task { await viewModel.toggleMic(.right) }
                    }
                    LanguageMenu(
                        title: String(localized: "picker.targetLanguage", defaultValue: "Translate to"),
                        languages: LanguagePairCatalog.conversationTargetLanguages,
                        selection: viewModel.rightLanguage,
                        onSelect: viewModel.selectRightLanguage
                    )
                    .font(.subheadline)
                    .disabled(viewModel.activeSide != nil)
                }
            }
        }
        .frame(maxWidth: ReadableWidth.maximum)
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
    }
}

private struct ConversationBubbleView: View {
    let bubble: ConversationBubble
    let showsLanguageLabel: Bool

    var body: some View {
        HStack {
            if bubble.position == .right { Spacer(minLength: 40) }

            VStack(alignment: bubble.position == .left ? .leading : .trailing, spacing: 4) {
                if showsLanguageLabel {
                    Text(bubble.spokenLanguage.displayName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Text(bubble.originalText)
                    .padding(10)
                    .background(
                        bubble.position == .left ? Color(.secondarySystemBackground) : Color.accentColor.opacity(0.15),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                if !bubble.translatedText.isEmpty {
                    Text(bubble.translatedText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                }
            }

            if bubble.position == .left { Spacer(minLength: 40) }
        }
    }
}
