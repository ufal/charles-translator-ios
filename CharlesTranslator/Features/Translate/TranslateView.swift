import SwiftUI
import UIKit
import SwiftData

/// Text translation.
///
/// Layout adapts to the *window* width, not the device: iPad windows can be
/// freely resized (iPadOS 26), so a narrow iPad window gets the same stacked
/// layout as iPhone, and a wide one shows source and translation side by side.
///
/// Each language picker sits at the top of the pane it controls (HIG: keep
/// controls near the content they affect). The mic and swap are standard
/// toolbar items, so the system places them: the top bar on iPhone and iPad,
/// and the vertical control rail on iPhone Duo's outer display (and its inner
/// display in landscape).
struct TranslateView: View {
    @Environment(AppEnvironment.self) private var appEnvironment
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass

    @State private var didCopy = false
    @FocusState private var isInputFocused: Bool

    private var viewModel: TranslateViewModel { appEnvironment.translateViewModel }
    /// Side by side in wide windows, and in any short one (iPhone landscape is
    /// compact-height): stacking there leaves a one-line editor once the
    /// keyboard is up.
    private var isWide: Bool { horizontalSizeClass == .regular || verticalSizeClass == .compact }

    var body: some View {
        Group {
            if isWide {
                sideBySideLayout
            } else {
                stackedLayout
            }
        }
        .navigationTitle("Charles Translator")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Top-bar trailing rather than a bottom toolbar: on iPhone a bottom
            // toolbar collides with the tab bar. The system moves these items
            // to the vertical control rail on iPhone Duo, and on iPad they sit
            // beside the top tab bar.
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    viewModel.swapLanguages()
                } label: {
                    Label("Swap languages", systemImage: "arrow.left.arrow.right")
                }

                if viewModel.isSpeechRecognitionSupported {
                    MicToolbarButton(
                        isListening: viewModel.isListening,
                        showsOnDeviceIndicator: viewModel.isSpeechRecognitionOnDevice
                    ) {
                        Task { await viewModel.toggleMic() }
                    }
                }
            }

            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isInputFocused = false }
            }
        }
        // Translating is a task: when bars share a cramped vertical rail
        // (iPhone Duo outer display in landscape), keep the mic and swap and
        // minimize the tab bar instead.
        .prefersToolbarItemsWhenCompressed()
        .task {
            if viewModel.historyStore == nil {
                viewModel.historyStore = SwiftDataHistoryStore(modelContext: modelContext)
            }
        }
        .onDisappear {
            viewModel.stopListeningIfNeeded()
            // Leaving the tab with the keyboard up would otherwise keep a stale
            // keyboard gap if the window resizes while the tab is hidden.
            isInputFocused = false
        }
        .onChange(of: appEnvironment.pendingTranslateReload) { _, item in
            guard let item else { return }
            viewModel.consumeHistoryReload(item)
            appEnvironment.pendingTranslateReload = nil
        }
        .sensoryFeedback(.success, trigger: didCopy)
    }

    // MARK: - Layouts

    private var stackedLayout: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                sourceLanguageMenu
                inputEditor
                    .frame(minHeight: 120)
                inputStatus
                Divider()
                targetLanguageMenu
                outputSection
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var sideBySideLayout: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                sourceLanguageMenu
                inputEditor
                    .frame(maxHeight: .infinity)
                inputStatus
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    targetLanguageMenu
                    outputSection
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Input

    private var inputEditor: some View {
        TextEditor(text: Binding(
            get: { viewModel.inputText },
            set: { viewModel.setInputText($0, inputType: .keyboard) }
        ))
        .font(isWide ? .title3 : .body)
        .focused($isInputFocused)
        .scrollContentBackground(.hidden)
        .overlay(alignment: .topLeading) {
            if viewModel.inputText.isEmpty {
                Text("Enter text")
                    .font(isWide ? .title3 : .body)
                    .foregroundStyle(.tertiary)
                    .padding(.top, 8)
                    .padding(.leading, 5)
                    .allowsHitTesting(false)
            }
        }
    }

    @ViewBuilder
    private var inputStatus: some View {
        if viewModel.isOverCharacterLimit {
            Text("\(viewModel.inputText.count)/\(TranslateViewModel.maxCharacters)")
                .font(.caption)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }

        if let errorMessage = viewModel.errorMessage {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(.red)

                if viewModel.canRetryTranslation {
                    Button("Try Again") {
                        viewModel.retryTranslation()
                    }
                    .font(.footnote.weight(.semibold))
                }
            }
        }
    }

    // MARK: - Output

    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.isTranslating {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
            } else if !viewModel.outputText.isEmpty {
                Text(viewModel.outputText)
                    .font(isWide ? .title2 : .title3)
                    .textSelection(.enabled)

                HStack(spacing: 20) {
                    Button {
                        viewModel.speakOutput()
                    } label: {
                        Label("Speak Translation", systemImage: "speaker.wave.2")
                    }

                    Button {
                        UIPasteboard.general.string = viewModel.outputText
                        didCopy.toggle()
                    } label: {
                        Label("Copy Translation", systemImage: "doc.on.doc")
                    }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .font(.title3)
            }
        }
    }

    // MARK: - Language pickers (pane headers)

    private var sourceLanguageMenu: some View {
        LanguageMenu(
            title: String(localized: "picker.sourceLanguage", defaultValue: "Translate from"),
            languages: LanguagePairCatalog.allSourceLanguages,
            selection: viewModel.sourceLanguage,
            onSelect: viewModel.selectSourceLanguage
        )
        .font(.headline)
    }

    private var targetLanguageMenu: some View {
        LanguageMenu(
            title: String(localized: "picker.targetLanguage", defaultValue: "Translate to"),
            languages: viewModel.reachableTargetLanguages,
            selection: viewModel.targetLanguage,
            onSelect: viewModel.selectTargetLanguage
        )
        .font(.headline)
    }
}
