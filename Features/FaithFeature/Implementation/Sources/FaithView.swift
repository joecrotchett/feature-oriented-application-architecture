import SwiftUI

/// Placeholder view for the Faith tab.
struct FaithView: View {
    var body: some View {
        ContentUnavailableView(
            "Coming Soon",
            systemImage: "book.pages",
            description: Text("Faith content is on the way."),
        )
    }
}

#Preview {
    FaithView()
}
