//
//  AcousticResonance.swift
//  SniperTap
//

import SpriteKit
import AVFoundation

/// Manages all sound effects and haptic feedback throughout the game
final class AcousticResonance {

    static let shared = AcousticResonance()

    private var cachedTones: [String: SKAction] = [:]
    private let hapticGenerator = UIImpactFeedbackGenerator(style: .light)
    private let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationHaptic = UINotificationFeedbackGenerator()

    private init() {
        hapticGenerator.prepare()
        heavyHaptic.prepare()
    }

    // MARK: - Haptic Feedback

    func emitTapPulse() {
        hapticGenerator.impactOccurred()
    }

    func emitHeavyPulse() {
        heavyHaptic.impactOccurred()
    }

    func emitSuccessSignal() {
        notificationHaptic.notificationOccurred(.success)
    }

    func emitWarningSignal() {
        notificationHaptic.notificationOccurred(.warning)
    }

    func emitFailureSignal() {
        notificationHaptic.notificationOccurred(.error)
    }

    // MARK: - Sound Actions (for SpriteKit nodes)

    func correctTapTone() -> SKAction {
        if let cached = cachedTones["correctTap"] { return cached }
        let action = SKAction.playSoundFileNamed("", waitForCompletion: false)
        // Placeholder: In production, replace with actual sound file
        cachedTones["correctTap"] = action
        return action
    }

    // MARK: - Particle burst for correct taps

    static func burstParticleEmitter(at position: CGPoint, parentNode: SKNode, tint: UIColor = ChromaticPalette.goldenEmber) {
        let emitter = SKEmitterNode()
        emitter.particleBirthRate = 60
        emitter.numParticlesToEmit = 20
        emitter.particleLifetime = 0.5
        emitter.particleLifetimeRange = 0.2
        emitter.emissionAngleRange = .pi * 2
        emitter.particleSpeed = 120
        emitter.particleSpeedRange = 60
        emitter.particleAlpha = 0.9
        emitter.particleAlphaSpeed = -1.8
        emitter.particleScale = 0.08
        emitter.particleScaleRange = 0.04
        emitter.particleScaleSpeed = -0.1
        emitter.particleColor = tint
        emitter.particleColorBlendFactor = 1.0
        emitter.position = position

        // Use a simple circle texture
        let circleSize = CGSize(width: 12, height: 12)
        UIGraphicsBeginImageContextWithOptions(circleSize, false, 0)
        tint.setFill()
        UIBezierPath(ovalIn: CGRect(origin: .zero, size: circleSize)).fill()
        let circleImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        if let img = circleImage {
            emitter.particleTexture = SKTexture(image: img)
        }

        parentNode.addChild(emitter)

        let removeAction = SKAction.sequence([
            SKAction.wait(forDuration: 1.0),
            SKAction.removeFromParent()
        ])
        emitter.run(removeAction)
    }

    // MARK: - Score popup label

    static func spawnScorePopup(text: String, at position: CGPoint, parentNode: SKNode, color: UIColor = ChromaticPalette.goldenEmber) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = ProportionAnchor.scaledFont(baseSize: 22)
        label.fontColor = color
        label.position = CGPoint(x: position.x, y: position.y + 20)
        label.zPosition = 200
        parentNode.addChild(label)

        let moveUp = SKAction.moveBy(x: 0, y: 50, duration: 0.6)
        let fadeOut = SKAction.fadeOut(withDuration: 0.6)
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.15)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.45)

        let group = SKAction.group([moveUp, fadeOut, SKAction.sequence([scaleUp, scaleDown])])
        label.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }
}
