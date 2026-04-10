//
//  TilePedestalNode.swift
//  SniperTap
//
//  SpriteKit node representing a single mahjong tile on the arena

import SpriteKit

final class TilePedestalNode: SKNode {

    let blueprint: CeramicTileBlueprint
    private var faceSprite: SKSpriteNode!
    private var pedestalFrame: SKShapeNode!
    private var glowRing: SKShapeNode?
    private var isMarkedTarget: Bool = false

    private let pedestalSize: CGSize

    init(blueprint: CeramicTileBlueprint, magnitude: CGFloat) {
        self.blueprint = blueprint
        self.pedestalSize = CGSize(width: magnitude, height: magnitude * 1.3)
        super.init()
        self.isUserInteractionEnabled = false
        self.name = blueprint.uniqueTag
        assemblePedestal()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Assembly

    private func assemblePedestal() {
        // Shadow beneath
        let shadowPath = UIBezierPath(roundedRect:
            CGRect(x: -pedestalSize.width / 2 + 2,
                   y: -pedestalSize.height / 2 - 2,
                   width: pedestalSize.width,
                   height: pedestalSize.height),
            cornerRadius: 6)
        let shadow = SKShapeNode(path: shadowPath.cgPath)
        shadow.fillColor = ChromaticPalette.tileShadow
        shadow.strokeColor = .clear
        shadow.zPosition = -1
        addChild(shadow)

        // Main tile body
        let bodyRect = CGRect(x: -pedestalSize.width / 2,
                              y: -pedestalSize.height / 2,
                              width: pedestalSize.width,
                              height: pedestalSize.height)
        let bodyPath = UIBezierPath(roundedRect: bodyRect, cornerRadius: 6)
        pedestalFrame = SKShapeNode(path: bodyPath.cgPath)
        pedestalFrame.fillColor = ChromaticPalette.tileBaseSheen
        pedestalFrame.strokeColor = UIColor(white: 0.7, alpha: 0.8)
        pedestalFrame.lineWidth = 1.0
        pedestalFrame.zPosition = 0
        addChild(pedestalFrame)

        // Tile face image
        let textureName = blueprint.artworkIdentifier
        let texture = SKTexture(imageNamed: textureName)
        let spriteInset: CGFloat = 6
        faceSprite = SKSpriteNode(texture: texture,
                                  size: CGSize(width: pedestalSize.width - spriteInset,
                                               height: pedestalSize.height - spriteInset))
        faceSprite.zPosition = 1
        addChild(faceSprite)

        // Bomb indicator for volatile tiles
        if blueprint.isVolatilePayload {
            let bombGlow = SKShapeNode(circleOfRadius: pedestalSize.width * 0.55)
            bombGlow.fillColor = UIColor(red: 1, green: 0, blue: 0, alpha: 0.08)
            bombGlow.strokeColor = ChromaticPalette.crimsonFlare.withAlphaComponent(0.4)
            bombGlow.lineWidth = 1.5
            bombGlow.zPosition = -0.5
            addChild(bombGlow)

            let pulse = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.3, duration: 0.5),
                SKAction.fadeAlpha(to: 0.1, duration: 0.5)
            ])
            bombGlow.run(SKAction.repeatForever(pulse))
        }
    }

    // MARK: - Target highlighting

    func illuminateAsTarget() {
        guard !isMarkedTarget else { return }
        isMarkedTarget = true

        let ringRadius = max(pedestalSize.width, pedestalSize.height) * 0.6
        glowRing = SKShapeNode(circleOfRadius: ringRadius)
        glowRing?.fillColor = .clear
        glowRing?.strokeColor = ChromaticPalette.goldenEmber.withAlphaComponent(0.6)
        glowRing?.lineWidth = 2.0
        glowRing?.zPosition = 2
        glowRing?.alpha = 0
        if let ring = glowRing {
            addChild(ring)
            ring.run(SKAction.fadeAlpha(to: 0.8, duration: 0.2))
        }
    }

    func extinguishHighlight() {
        glowRing?.removeFromParent()
        glowRing = nil
        isMarkedTarget = false
    }

    // MARK: - Tap Animations

    func animateCorrectTap(completion: @escaping () -> Void) {
        let scaleUp = SKAction.scale(to: 1.3, duration: 0.08)
        let fadeAway = SKAction.fadeOut(withDuration: 0.15)
        let shrink = SKAction.scale(to: 0.1, duration: 0.15)
        let burst = SKAction.group([fadeAway, shrink])

        run(SKAction.sequence([scaleUp, burst])) {
            completion()
        }
    }

    func animateIncorrectTap(completion: @escaping () -> Void) {
        let originalColor = pedestalFrame.fillColor

        let flashRed = SKAction.run { [weak self] in
            self?.pedestalFrame.fillColor = ChromaticPalette.crimsonFlare
        }
        let waitBrief = SKAction.wait(forDuration: 0.1)
        let restoreColor = SKAction.run { [weak self] in
            self?.pedestalFrame.fillColor = originalColor
        }
        let shake1 = SKAction.moveBy(x: -6, y: 0, duration: 0.04)
        let shake2 = SKAction.moveBy(x: 12, y: 0, duration: 0.04)
        let shake3 = SKAction.moveBy(x: -6, y: 0, duration: 0.04)
        let shakeGroup = SKAction.sequence([shake1, shake2, shake3])

        let fullSequence = SKAction.sequence([
            flashRed, shakeGroup, waitBrief,
            flashRed, shakeGroup, waitBrief,
            restoreColor
        ])
        run(fullSequence) {
            completion()
        }
    }

    func animateBombExplosion(completion: @escaping () -> Void) {
        let expand = SKAction.scale(to: 2.0, duration: 0.2)
        let flash = SKAction.run { [weak self] in
            self?.pedestalFrame.fillColor = ChromaticPalette.crimsonFlare
        }
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)

        run(SKAction.sequence([flash, expand, fadeOut])) {
            completion()
        }
    }

    // MARK: - Entrance Animation

    func animateEntrance(delay: TimeInterval) {
        self.alpha = 0
        self.setScale(0.3)
        let wait = SKAction.wait(forDuration: delay)
        let appear = SKAction.fadeAlpha(to: 1.0, duration: 0.2)
        let grow = SKAction.scale(to: 1.0, duration: 0.2)
        grow.timingMode = .easeOut
        let entrance = SKAction.group([appear, grow])
        run(SKAction.sequence([wait, entrance]))
    }

    // MARK: - Timeout fade

    func animateTimeout(completion: @escaping () -> Void) {
        let shrink = SKAction.scale(to: 0.5, duration: 0.3)
        let fade = SKAction.fadeOut(withDuration: 0.3)
        let group = SKAction.group([shrink, fade])
        run(group) {
            completion()
        }
    }

    // MARK: - Hit test

    func containsPoint(_ point: CGPoint, expandRadius: CGFloat = 0) -> Bool {
        let halfW = pedestalSize.width / 2 + expandRadius
        let halfH = pedestalSize.height / 2 + expandRadius
        let localPoint = convert(point, from: parent!)
        return abs(localPoint.x) <= halfW && abs(localPoint.y) <= halfH
    }
}
