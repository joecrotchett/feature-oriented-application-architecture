import SwiftUI

/// A single animated heart particle using KeyframeAnimator.
/// Floats upward from the favorite button with randomized path and timing.
struct FloatingHeartView: View {
    let particle: HeartParticle
    let color: Color

    @State private var startAnimation = false

    var body: some View {
        KeyframeAnimator(
            initialValue: AnimationState(),
            trigger: startAnimation,
        ) { state in
            Image(systemName: "heart.fill")
                .font(.title3)
                .foregroundStyle(color)
                .scaleEffect(state.scale)
                .opacity(state.opacity)
                .offset(x: state.xOffset, y: state.yOffset)
                .rotationEffect(.degrees(state.rotation))
        } keyframes: { _ in
            KeyframeTrack(\.scale) {
                LinearKeyframe(0, duration: 0)
                LinearKeyframe(particle.maxScale, duration: 0.4)
                LinearKeyframe(particle.maxScale, duration: 0.7)
                LinearKeyframe(0.5, duration: 0.4)
            }

            KeyframeTrack(\.opacity) {
                LinearKeyframe(0, duration: 0)
                LinearKeyframe(1.0, duration: 0.2)
                LinearKeyframe(1.0, duration: 0.9)
                LinearKeyframe(0.0, duration: 0.4)
            }

            KeyframeTrack(\.yOffset) {
                CubicKeyframe(particle.yTarget, duration: 1.5)
            }

            KeyframeTrack(\.xOffset) {
                CubicKeyframe(particle.xTarget, duration: 1.5)
            }

            KeyframeTrack(\.rotation) {
                CubicKeyframe(particle.rotation, duration: 1.5)
            }
        }
        .onAppear {
            Task {
                try? await Task.sleep(for: .seconds(particle.delay))
                startAnimation = true
            }
        }
    }
}

// MARK: - Animation State

extension FloatingHeartView {
    struct AnimationState {
        var scale: CGFloat = 0
        var opacity: Double = 0
        var xOffset: CGFloat = 0
        var yOffset: CGFloat = 0
        var rotation: Double = 0
    }
}
