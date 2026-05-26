import DesignSystem
import SwiftUI

/// Blue branded header with "More" title for the More tab.
struct MoreHeaderView: View {
    var body: some View {
        VStack(alignment: .leading) {
            Text("More")
                .font(.largeTitle)
                .bold()
                .foregroundStyle(.white)
                .padding(.top, 60)
                .padding(.bottom, 40)
                .padding(.horizontal, DesignSystem.Spacing.large)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(DesignSystem.BrandColor.kLoveBlue)
    }
}

#Preview {
    MoreHeaderView()
}
