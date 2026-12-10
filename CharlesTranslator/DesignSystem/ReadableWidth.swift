import SwiftUI

/// The widest a column of running text should get before lines become hard to
/// follow. iPad windows can be anything from phone-narrow to a full 13" screen
/// in landscape, so text-heavy screens cap their content to this width and
/// center it (HIG: Layout — readable content width).
enum ReadableWidth {
    static let maximum: CGFloat = 720
}

extension View {
    /// Centers a scroll view's content (List, Form, ScrollView) in a readable
    /// column on wide windows while the scroll view itself — and its scroll
    /// indicator and edge effects — still spans the full window.
    ///
    /// In narrow windows it leaves the system's default margins untouched.
    func readableContentMargins(maxWidth: CGFloat = ReadableWidth.maximum) -> some View {
        modifier(ReadableContentMargins(maxWidth: maxWidth))
    }
}

private struct ReadableContentMargins: ViewModifier {
    let maxWidth: CGFloat
    @State private var margins: Margins?

    private struct Margins: Equatable {
        var leading: CGFloat
        var trailing: CGFloat
    }

    func body(content: Content) -> some View {
        content
            .contentMargins(.leading, margins?.leading, for: .scrollContent)
            .contentMargins(.trailing, margins?.trailing, for: .scrollContent)
            .onGeometryChange(for: Margins?.self) { proxy in
                // `proxy.size` is the visible width beside the iPad sidebar, but
                // the scroll view itself extends under the sidebar (reported as a
                // leading safe-area inset) and content margins are measured from
                // its full edge — so the sidebar's width goes on top of the
                // centering inset.
                let inset = (proxy.size.width - maxWidth) / 2
                // `nil` keeps the system default margins (e.g. inset-grouped Form).
                guard inset > 0 else { return nil }
                return Margins(
                    leading: proxy.safeAreaInsets.leading + inset,
                    trailing: proxy.safeAreaInsets.trailing + inset
                )
            } action: { newMargins in
                margins = newMargins
            }
    }
}
