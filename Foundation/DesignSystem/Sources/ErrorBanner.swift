import SwiftUI

/// A reusable inline error banner for displaying user-facing error messages.
/// Shows a red callout-sized message when present, collapses when nil.
public struct ErrorBanner: View {
    let message: String?

    public init(message: String?) {
        self.message = message
    }

    public var body: some View {
        if let message {
            Text(message)
                .foregroundStyle(.red)
                .font(.callout)
                .multilineTextAlignment(.center)
        }
    }
}
