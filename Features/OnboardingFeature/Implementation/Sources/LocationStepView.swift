import DesignSystem
import SwiftUI

/// Location permission step — explains why location access is needed.
struct LocationStepView: View {
    var body: some View {
        VStack(spacing: DesignSystem.Spacing.large) {
            ZStack {
                Circle()
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 192, height: 192) // One-off illustration dimension

                // Stylized mappin icon
                ZStack {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 80)) // Illustration-scale icon
                        .foregroundStyle(DesignSystem.BrandColor.kLoveBlue.opacity(0.2))

                    Circle()
                        .fill(DesignSystem.BrandColor.kLovePink)
                        .frame(width: 48, height: 48)
                        .overlay(
                            Circle()
                                .stroke(.white, lineWidth: 4),
                        )
                        .overlay(
                            Circle()
                                .fill(.white)
                                .frame(width: 16, height: 16),
                        )
                        .shadow(radius: 10)
                }
            }
            .padding(.bottom, DesignSystem.Spacing.small)

            Text("Your Station!")
                .font(.title)
                .bold()

            Text("We are asking for location in order to determine the radio station nearest you. You can change this any time in your phone's settings.")
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
    }
}

#Preview {
    LocationStepView()
        .padding(.horizontal, DesignSystem.Spacing.extraLarge)
        .multilineTextAlignment(.center)
}
