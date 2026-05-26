import Foundation

/// A single heart particle for the floating hearts animation on favorite toggle.
struct HeartParticle: Identifiable, Equatable {
    let id = UUID()
    let xTarget: CGFloat = .random(in: -40 ... 40)
    let yTarget: CGFloat = .random(in: -160 ... -100)
    let maxScale: CGFloat = .random(in: 0.8 ... 1.3)
    let rotation: Double = .random(in: -30 ... 30)
    let delay: Double = .random(in: 0 ... 0.2)
}
