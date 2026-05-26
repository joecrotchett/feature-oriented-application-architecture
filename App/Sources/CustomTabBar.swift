import DesignSystem
import SwiftUI

/// Flat tab bar matching design comps — replaces iOS 26's Liquid Glass TabView.
struct CustomTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        VStack(spacing: 0) {
            Divider()

            HStack {
                ForEach(AppTab.allCases) { tab in
                    Spacer()
                    Button {
                        selectedTab = tab
                    } label: {
                        VStack(spacing: DesignSystem.Spacing.inlineText) {
                            Image(systemName: tab.icon)
                                .font(.title2)
                            Text(tab.title)
                                .font(.caption2)
                        }
                        .foregroundStyle(selectedTab == tab ? DesignSystem.BrandColor.kLoveBlue : .primary)
                        .frame(minWidth: DesignSystem.minimumTapTarget, minHeight: DesignSystem.minimumTapTarget)
                    }
                    Spacer()
                }
            }
            .accessibilityAddTraits(.isTabBar)
            .padding(.top, DesignSystem.Spacing.small)
            .padding(.bottom, DesignSystem.Spacing.small)
        }
        .background(Color(.systemBackground))
    }
}

#Preview {
    @Previewable @State var selectedTab = AppTab.music
    VStack {
        Spacer()
        CustomTabBar(selectedTab: $selectedTab)
    }
}
