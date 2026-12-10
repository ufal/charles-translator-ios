import SwiftUI

/// A language selector as a native pull-down menu (a checkmarked inline
/// picker). Choosing one of six languages doesn't warrant a modal sheet; a menu
/// is the platform idiom on both iPhone and iPad, and it works with pointer and
/// keyboard on iPad.
struct LanguageMenu: View {
    let title: String
    let languages: [Language]
    let selection: Language
    let onSelect: (Language) -> Void

    var body: some View {
        Menu {
            Picker(title, selection: Binding(get: { selection }, set: onSelect)) {
                ForEach(languages) { language in
                    Text(language.displayName).tag(language)
                }
            }
            .pickerStyle(.inline)
        } label: {
            HStack(spacing: 4) {
                Text(selection.displayName)
                    .lineLimit(1)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .contentShape(.rect)
        }
        .tint(.primary)
        .accessibilityLabel(title)
        .accessibilityValue(selection.displayName)
    }
}

struct SwapButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Swap languages", systemImage: "arrow.left.arrow.right")
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .frame(width: 32, height: 32)
                .contentShape(.rect)
        }
        .buttonStyle(.borderless)
        .tint(.secondary)
    }
}
