//
//  ArenaPresenter.swift
//  SniperTap
//
//  Main SpriteKit game scene — orchestrates waves, rules, scoring, and all interactions

import SpriteKit

protocol ArenaPresenterDelegate: AnyObject {
    func arenaDidConclude(finalScore: Int, bestScore: Int, accuracy: Double, peakCombo: Int)
}

final class ArenaPresenter: SKScene {

    // MARK: - State

    private enum ContestPhase {
        case dormant
        case active
        case intermission
        case concluded
    }

    weak var contestDelegate: ArenaPresenterDelegate?
    var chosenDifficulty: SkirmishDifficulty = .blitz

    // Sub-systems
    private let verdictOracle = VerdictOracle()
    private let cascadeTracker = CascadeAccumulator()
    private let volleyManifest = VolleyManifest()
    private let ledgerKeeper = LedgerKeeper()
    private let acousticEngine = AcousticResonance.shared

    // State
    private var contestPhase: ContestPhase = .dormant
    private var remainingSeconds: TimeInterval = 60
    private var lastUpdateTime: TimeInterval = 0
    private var activeDecree: TargetDecree?
    private var activePedestals: [TilePedestalNode] = []
    private var waveTimer: TimeInterval = 0
    private var currentWaveDuration: TimeInterval = 1.5
    private var isTouchLocked: Bool = false
    private var waveCountdownFrozen: Bool = false   // Freeze wave timer during entrance

    // MARK: - HUD Nodes

    private var timerLabel: SKLabelNode!
    private var scoreLabel: SKLabelNode!
    private var comboLabel: SKLabelNode!
    private var ruleLabel: SKLabelNode!
    private var waveLabel: SKLabelNode!
    private var comboBarNode: SKShapeNode!
    private var backgroundGradientNode: SKSpriteNode!
    private var frenzyOverlay: SKShapeNode?

    // MARK: - Z Positions

    private let zBackground: CGFloat = 0
    private let zTileLayer: CGFloat = 10
    private let zParticles: CGFloat = 20
    private let zHUD: CGFloat = 30
    private let zRuleDisplay: CGFloat = 40
    private let zOverlay: CGFloat = 50

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        remainingSeconds = chosenDifficulty.roundDuration
        constructBackground()
        constructHUD()
        constructRuleDisplay()
        commenceContest()
    }

    // MARK: - Background

    private func constructBackground() {
        let gradientTexture = fabricateGradientTexture(
            size: size,
            topColor: ChromaticPalette.azureCrest,
            bottomColor: ChromaticPalette.obsidianFloor
        )
        backgroundGradientNode = SKSpriteNode(texture: gradientTexture, size: size)
        backgroundGradientNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        backgroundGradientNode.zPosition = zBackground
        addChild(backgroundGradientNode)

        // Decorative grid lines
        for i in 1..<6 {
            let xPos = size.width * CGFloat(i) / 6.0
            let vertLine = SKShapeNode(rectOf: CGSize(width: 0.5, height: size.height * 0.5))
            vertLine.position = CGPoint(x: xPos, y: size.height / 2)
            vertLine.fillColor = UIColor.white.withAlphaComponent(0.03)
            vertLine.strokeColor = .clear
            vertLine.zPosition = zBackground + 1
            addChild(vertLine)
        }
    }

    private func fabricateGradientTexture(size: CGSize, topColor: UIColor, bottomColor: UIColor) -> SKTexture {
        UIGraphicsBeginImageContextWithOptions(size, true, 1.0)
        guard let ctx = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return SKTexture()
        }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let colors = [topColor.cgColor, bottomColor.cgColor] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]
        if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) {
            ctx.drawLinearGradient(gradient,
                                  start: CGPoint(x: 0, y: 0),
                                  end: CGPoint(x: 0, y: size.height),
                                  options: [])
        }
        let image = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return SKTexture(image: image)
    }

    // MARK: - HUD Construction

    private func constructHUD() {
        let hudY = size.height - ProportionAnchor.safeTopInset - 30
        let fontSize = ProportionAnchor.scaledFont(baseSize: 16)

        // Timer
        timerLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        timerLabel.fontSize = ProportionAnchor.scaledFont(baseSize: 28)
        timerLabel.fontColor = ChromaticPalette.ivoryScript
        timerLabel.position = CGPoint(x: size.width / 2, y: hudY)
        timerLabel.zPosition = zHUD
        timerLabel.horizontalAlignmentMode = .center
        addChild(timerLabel)

        // Score
        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        scoreLabel.fontSize = fontSize
        scoreLabel.fontColor = ChromaticPalette.goldenEmber
        scoreLabel.position = CGPoint(x: 20, y: hudY)
        scoreLabel.zPosition = zHUD
        scoreLabel.horizontalAlignmentMode = .left
        addChild(scoreLabel)

        // Combo — offset from right edge to avoid pause button overlap
        comboLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        comboLabel.fontSize = fontSize
        comboLabel.fontColor = ChromaticPalette.comboNormal
        comboLabel.position = CGPoint(x: size.width - 60, y: hudY)
        comboLabel.zPosition = zHUD
        comboLabel.horizontalAlignmentMode = .right
        addChild(comboLabel)

        // Wave indicator
        waveLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        waveLabel.fontSize = ProportionAnchor.scaledFont(baseSize: 12)
        waveLabel.fontColor = ChromaticPalette.silverMist
        waveLabel.position = CGPoint(x: size.width / 2, y: hudY - 24)
        waveLabel.zPosition = zHUD
        waveLabel.horizontalAlignmentMode = .center
        addChild(waveLabel)

        // Combo progress bar
        let barWidth = size.width * 0.6
        let barHeight: CGFloat = 4
        let barY = hudY - 40

        let barBackground = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 2)
        barBackground.position = CGPoint(x: size.width / 2, y: barY)
        barBackground.fillColor = UIColor.white.withAlphaComponent(0.1)
        barBackground.strokeColor = .clear
        barBackground.zPosition = zHUD
        addChild(barBackground)

        comboBarNode = SKShapeNode(rectOf: CGSize(width: 1, height: barHeight), cornerRadius: 2)
        comboBarNode.position = CGPoint(x: size.width / 2 - barWidth / 2, y: barY)
        comboBarNode.fillColor = ChromaticPalette.ceruleanGlow
        comboBarNode.strokeColor = .clear
        comboBarNode.zPosition = zHUD + 1
        addChild(comboBarNode)

        refreshHUD()
    }

    // MARK: - Rule Display

    private func constructRuleDisplay() {
        let ruleY = ProportionAnchor.safeBottomInset + size.height * 0.08

        // Background strip for rule
        let stripWidth = size.width * 0.85
        let stripHeight: CGFloat = 50
        let strip = SKShapeNode(rectOf: CGSize(width: stripWidth, height: stripHeight), cornerRadius: 12)
        strip.position = CGPoint(x: size.width / 2, y: ruleY)
        strip.fillColor = UIColor.black.withAlphaComponent(0.4)
        strip.strokeColor = ChromaticPalette.ceruleanGlow.withAlphaComponent(0.3)
        strip.lineWidth = 1
        strip.zPosition = zRuleDisplay
        addChild(strip)

        ruleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        ruleLabel.fontSize = ProportionAnchor.scaledFont(baseSize: 20)
        ruleLabel.fontColor = ChromaticPalette.ivoryScript
        ruleLabel.position = CGPoint(x: size.width / 2, y: ruleY - 8)
        ruleLabel.zPosition = zRuleDisplay + 1
        ruleLabel.horizontalAlignmentMode = .center
        addChild(ruleLabel)
    }

    // MARK: - HUD Refresh

    private func refreshHUD() {
        let seconds = Int(ceil(remainingSeconds))
        timerLabel.text = String(format: "%02d", max(seconds, 0))
        scoreLabel.text = "Score: \(ledgerKeeper.runningTally)"

        let chain = cascadeTracker.currentChain
        if chain > 0 {
            comboLabel.text = "x\(chain)"
        } else {
            comboLabel.text = ""
        }

        // Timer color warning
        if remainingSeconds <= 10 {
            timerLabel.fontColor = ChromaticPalette.crimsonFlare
        } else if remainingSeconds <= 20 {
            timerLabel.fontColor = ChromaticPalette.comboHeated
        } else {
            timerLabel.fontColor = ChromaticPalette.ivoryScript
        }

        // Combo color
        if cascadeTracker.isFrenzyActive {
            comboLabel.fontColor = ChromaticPalette.comboFrenzy
        } else if chain >= 10 {
            comboLabel.fontColor = ChromaticPalette.comboHeated
        } else {
            comboLabel.fontColor = ChromaticPalette.comboNormal
        }

        waveLabel.text = "Wave \(volleyManifest.currentWaveOrdinal)"

        // Update combo bar
        let barMaxWidth = size.width * 0.6
        let fraction = cascadeTracker.intensityFraction
        let barWidth = max(barMaxWidth * fraction, 1)
        let barRect = CGRect(x: 0, y: -2, width: barWidth, height: 4)
        comboBarNode.path = UIBezierPath(roundedRect: barRect, cornerRadius: 2).cgPath
        comboBarNode.position.x = size.width / 2 - barMaxWidth / 2
    }

    // MARK: - Game Flow

    private func commenceContest() {
        contestPhase = .active
        lastUpdateTime = 0
        launchNextWave()
    }

    private func launchNextWave() {
        guard contestPhase == .active else { return }

        // Freeze wave countdown during preparation
        waveCountdownFrozen = true
        isTouchLocked = true

        // Clear existing tiles
        dissolveActivePedestals()

        let spec = volleyManifest.dispatchNextWave()
        verdictOracle.advanceWave()

        // Generate tiles with guaranteed targets
        var tiles = CeramicKiln.assembleWaveBatch(quantity: spec.tileCount, includeBombs: spec.includeBombs)

        // Generate decree
        activeDecree = verdictOracle.pronounceDecree(availableTiles: tiles)

        // Ensure at least one target exists
        if let decree = activeDecree {
            let hasTarget = tiles.contains { decree.isTileTargeted($0, allTilesInWave: tiles) }
            if !hasTarget {
                let extras = fabricateGuaranteedTargets(for: decree, existingTiles: tiles)
                tiles.append(contentsOf: extras)
            }
        }

        // Update rule display with animation
        if let decree = activeDecree {
            ruleLabel.text = decree.descriptionText
            ruleLabel.setScale(1.2)
            ruleLabel.run(SKAction.scale(to: 1.0, duration: 0.2))

            if decree.kind == .exclusionMandate {
                ruleLabel.fontColor = ChromaticPalette.crimsonFlare
            } else {
                ruleLabel.fontColor = ChromaticPalette.ivoryScript
            }
        }

        // Calculate entrance animation total time
        currentWaveDuration = spec.displayDuration * chosenDifficulty.tileSpeedFactor
        let entranceDelay = Double(tiles.count) * 0.04 + 0.25

        // Intermission: let player read the rule before tiles appear
        let intermissionDuration: TimeInterval = volleyManifest.currentWaveOrdinal <= 1 ? 1.2 : 0.8
        let intermission = SKAction.wait(forDuration: intermissionDuration)

        run(intermission) { [weak self] in
            guard let self = self else { return }

            // Distribute tiles on arena
            self.distributeTilesOnArena(tiles: tiles)
            self.refreshHUD()

            // Unfreeze wave timer AFTER entrance animations finish
            let entranceWait = SKAction.wait(forDuration: entranceDelay)
            self.run(entranceWait) { [weak self] in
                guard let self = self else { return }
                self.waveTimer = self.currentWaveDuration
                self.waveCountdownFrozen = false
                self.isTouchLocked = false
            }
        }
    }

    private func fabricateGuaranteedTargets(for decree: TargetDecree, existingTiles: [CeramicTileBlueprint]) -> [CeramicTileBlueprint] {
        switch decree.kind {
        case .designatedTile:
            if let suit = decree.pinnedSuit, let num = decree.pinnedNumber {
                return [CeramicTileBlueprint(kind: .suited(suit, num))]
            }
        case .suitRestriction:
            if let suit = decree.pinnedSuit {
                let num = Int.random(in: 1...9)
                return [CeramicTileBlueprint(kind: .suited(suit, num))]
            }
        case .windHarvest:
            let wind = GaleDirection.allCases.randomElement()!
            return [CeramicTileBlueprint(kind: .wind(wind))]
        case .pairRecognition:
            // Need at least one pair — pick a random suited tile from existing and duplicate it
            let suited = existingTiles.filter { $0.suitCategory != nil }
            if let chosen = suited.randomElement(), let suit = chosen.suitCategory, let num = chosen.faceValue {
                return [CeramicTileBlueprint(kind: .suited(suit, num))]
            } else {
                let suit = PorcelainSuit.allCases.randomElement()!
                let num = Int.random(in: 1...9)
                return [
                    CeramicTileBlueprint(kind: .suited(suit, num)),
                    CeramicTileBlueprint(kind: .suited(suit, num))
                ]
            }
        case .sequenceOrigin:
            // Need 3 consecutive suited tiles of the same suit (e.g. 3,4,5)
            let suit = PorcelainSuit.allCases.randomElement()!
            let startNum = Int.random(in: 1...7)  // max start is 7 so 7,8,9
            return [
                CeramicTileBlueprint(kind: .suited(suit, startNum)),
                CeramicTileBlueprint(kind: .suited(suit, startNum + 1)),
                CeramicTileBlueprint(kind: .suited(suit, startNum + 2))
            ]
        case .exclusionMandate:
            // Exclusion targets all suited tiles except the pinned one; ensure at least one suited tile
            let suit = PorcelainSuit.allCases.randomElement()!
            let num = Int.random(in: 1...9)
            return [CeramicTileBlueprint(kind: .suited(suit, num))]
        }
        return []
    }

    private func distributeTilesOnArena(tiles: [CeramicTileBlueprint]) {
        let tileMag = ProportionAnchor.tileMagnitude
        let margin = tileMag * 0.7
        let arenaTop = size.height - ProportionAnchor.safeTopInset - size.height * 0.18
        let arenaBottom = ProportionAnchor.safeBottomInset + size.height * 0.18

        var placedPositions: [CGPoint] = []

        for (index, tileBP) in tiles.enumerated() {
            let pedestal = TilePedestalNode(blueprint: tileBP, magnitude: tileMag)
            pedestal.zPosition = zTileLayer

            // Find non-overlapping position
            var position = randomArenaPoint(top: arenaTop, bottom: arenaBottom, margin: margin)
            var attempts = 0
            while positionOverlaps(position, existing: placedPositions, threshold: tileMag * 1.1) && attempts < 30 {
                position = randomArenaPoint(top: arenaTop, bottom: arenaBottom, margin: margin)
                attempts += 1
            }

            pedestal.position = position
            placedPositions.append(position)
            addChild(pedestal)
            activePedestals.append(pedestal)

            pedestal.animateEntrance(delay: Double(index) * 0.04)
        }
    }

    private func randomArenaPoint(top: CGFloat, bottom: CGFloat, margin: CGFloat) -> CGPoint {
        let x = CGFloat.random(in: margin...(size.width - margin))
        let y = CGFloat.random(in: bottom...top)
        return CGPoint(x: x, y: y)
    }

    private func positionOverlaps(_ pos: CGPoint, existing: [CGPoint], threshold: CGFloat) -> Bool {
        for p in existing {
            let dx = pos.x - p.x
            let dy = pos.y - p.y
            if sqrt(dx * dx + dy * dy) < threshold {
                return true
            }
        }
        return false
    }

    private func dissolveActivePedestals() {
        for pedestal in activePedestals {
            pedestal.removeFromParent()
        }
        activePedestals.removeAll()
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard contestPhase == .active, !isTouchLocked else { return }
        guard let touch = touches.first else { return }

        let location = touch.location(in: self)

        // Frenzy mode expands hit radius
        let expandRadius: CGFloat = cascadeTracker.isFrenzyActive ? 10 : 0

        // Check if any pedestal was tapped
        var tappedPedestal: TilePedestalNode?
        for pedestal in activePedestals {
            if pedestal.containsPoint(location, expandRadius: expandRadius) {
                tappedPedestal = pedestal
                break
            }
        }

        guard let pedestal = tappedPedestal else { return }
        guard let decree = activeDecree else { return }

        let tile = pedestal.blueprint

        // Check bomb tiles
        if tile.isVolatilePayload {
            handleBombTap(pedestal: pedestal)
            return
        }

        let isTarget = decree.isTileTargeted(tile, allTilesInWave: activePedestals.map { $0.blueprint })

        if isTarget {
            handleCorrectTap(pedestal: pedestal)
        } else {
            handleIncorrectTap(pedestal: pedestal)
        }
    }

    private func handleCorrectTap(pedestal: TilePedestalNode) {
        acousticEngine.emitTapPulse()
        cascadeTracker.registerHit()

        let multiplier = cascadeTracker.activeMultiplier
        let earned = ledgerKeeper.creditCorrectTap(multiplier: multiplier)

        // Visual feedback
        AcousticResonance.burstParticleEmitter(at: pedestal.position, parentNode: self,
                                                tint: cascadeTracker.isFrenzyActive ? ChromaticPalette.crimsonFlare : ChromaticPalette.goldenEmber)

        let scoreText = "+\(earned)"
        AcousticResonance.spawnScorePopup(text: scoreText, at: pedestal.position, parentNode: self)

        // Combo animation
        if cascadeTracker.currentChain > 3 {
            animateComboFlash()
        }

        // Frenzy mode trigger
        if cascadeTracker.isFrenzyActive {
            engageFrenzyVisuals()
        }

        // Remove pedestal
        if let idx = activePedestals.firstIndex(where: { $0 === pedestal }) {
            activePedestals.remove(at: idx)
        }
        pedestal.animateCorrectTap {
            pedestal.removeFromParent()
        }

        refreshHUD()

        // Check if all targets cleared
        checkWaveCompletion()
    }

    private func handleIncorrectTap(pedestal: TilePedestalNode) {
        acousticEngine.emitWarningSignal()
        cascadeTracker.shatterChain()
        let penalty = ledgerKeeper.debitIncorrectTap()

        AcousticResonance.spawnScorePopup(text: "\(penalty)", at: pedestal.position, parentNode: self,
                                           color: ChromaticPalette.crimsonFlare)

        pedestal.animateIncorrectTap {}
        disengageFrenzyVisuals()
        screenShakeEffect(intensity: 4)

        refreshHUD()
    }

    private func handleBombTap(pedestal: TilePedestalNode) {
        acousticEngine.emitFailureSignal()

        // Bomb explosion
        AcousticResonance.burstParticleEmitter(at: pedestal.position, parentNode: self,
                                                tint: ChromaticPalette.crimsonFlare)

        pedestal.animateBombExplosion { [weak self] in
            pedestal.removeFromParent()
            self?.concludeContest()
        }

        if let idx = activePedestals.firstIndex(where: { $0 === pedestal }) {
            activePedestals.remove(at: idx)
        }

        screenShakeEffect(intensity: 12)
    }

    private func checkWaveCompletion() {
        guard let decree = activeDecree else { return }
        let remainingTargets = activePedestals.filter {
            !$0.blueprint.isVolatilePayload &&
            decree.isTileTargeted($0.blueprint, allTilesInWave: activePedestals.map { $0.blueprint })
        }

        if remainingTargets.isEmpty {
            // All targets cleared — brief celebration pause then next wave
            isTouchLocked = true
            waveCountdownFrozen = true
            let waitBrief = SKAction.wait(forDuration: 0.6)
            run(waitBrief) { [weak self] in
                self?.launchNextWave()
            }
        }
    }

    // MARK: - Wave Timeout

    private func handleWaveTimeout() {
        guard let decree = activeDecree else { return }

        isTouchLocked = true
        waveCountdownFrozen = true

        // Check for missed targets — apply penalty
        let missedTargets = activePedestals.filter {
            !$0.blueprint.isVolatilePayload &&
            decree.isTileTargeted($0.blueprint, allTilesInWave: activePedestals.map { $0.blueprint })
        }

        if !missedTargets.isEmpty {
            cascadeTracker.shatterChain()
            disengageFrenzyVisuals()

            for missed in missedTargets {
                missed.animateTimeout {}
            }
        }

        // Dissolve remaining tiles
        for pedestal in activePedestals {
            pedestal.animateTimeout {}
        }

        let waitForClear = SKAction.wait(forDuration: 0.7)
        run(waitForClear) { [weak self] in
            self?.activePedestals.removeAll()
            self?.children.filter { $0 is TilePedestalNode }.forEach { $0.removeFromParent() }
            self?.launchNextWave()
        }

        refreshHUD()
    }

    // MARK: - Visual Effects

    private func animateComboFlash() {
        let flash = SKShapeNode(rectOf: size)
        flash.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flash.fillColor = ChromaticPalette.ceruleanGlow.withAlphaComponent(0.1)
        flash.strokeColor = .clear
        flash.zPosition = zOverlay - 5
        addChild(flash)

        flash.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.3),
            SKAction.removeFromParent()
        ]))

        // Combo label bounce
        comboLabel.run(SKAction.sequence([
            SKAction.scale(to: 1.5, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.15)
        ]))
    }

    private func engageFrenzyVisuals() {
        guard frenzyOverlay == nil else { return }

        frenzyOverlay = SKShapeNode(rectOf: size)
        frenzyOverlay?.position = CGPoint(x: size.width / 2, y: size.height / 2)
        frenzyOverlay?.fillColor = ChromaticPalette.crimsonFlare.withAlphaComponent(0.05)
        frenzyOverlay?.strokeColor = .clear
        frenzyOverlay?.zPosition = zBackground + 2

        if let overlay = frenzyOverlay {
            addChild(overlay)
            let pulse = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.12, duration: 0.4),
                SKAction.fadeAlpha(to: 0.03, duration: 0.4)
            ])
            overlay.run(SKAction.repeatForever(pulse))
        }

        // Slight slow motion effect
        self.speed = 0.85
    }

    private func disengageFrenzyVisuals() {
        frenzyOverlay?.removeFromParent()
        frenzyOverlay = nil
        self.speed = 1.0
    }

    private func screenShakeEffect(intensity: CGFloat) {
        let shakeSeq = SKAction.sequence([
            SKAction.moveBy(x: -intensity, y: intensity * 0.5, duration: 0.03),
            SKAction.moveBy(x: intensity * 2, y: -intensity, duration: 0.03),
            SKAction.moveBy(x: -intensity, y: intensity * 0.5, duration: 0.03),
            SKAction.moveBy(x: 0, y: 0, duration: 0.02)
        ])

        // Apply to a camera or the scene's child nodes collectively
        for child in children {
            if child.zPosition < zOverlay {
                child.run(shakeSeq)
            }
        }
    }

    // MARK: - Game Over

    private func concludeContest() {
        guard contestPhase != .concluded else { return }
        contestPhase = .concluded
        isTouchLocked = true

        ledgerKeeper.sealLedger()
        disengageFrenzyVisuals()
        dissolveActivePedestals()

        // Brief pause before showing results
        let delay = SKAction.wait(forDuration: 0.8)
        run(delay) { [weak self] in
            guard let self = self else { return }
            self.contestDelegate?.arenaDidConclude(
                finalScore: self.ledgerKeeper.runningTally,
                bestScore: self.ledgerKeeper.fetchPinnacleRecord(),
                accuracy: self.ledgerKeeper.precisionRatio,
                peakCombo: self.cascadeTracker.peakChain
            )
        }
    }

    // MARK: - Update Loop

    override func update(_ currentTime: TimeInterval) {
        guard contestPhase == .active else { return }

        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }

        let deltaTime = currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        // Countdown timer
        remainingSeconds -= deltaTime
        if remainingSeconds <= 0 {
            remainingSeconds = 0
            concludeContest()
            return
        }

        // Wave timer — only count down when not frozen
        if !waveCountdownFrozen {
            waveTimer -= deltaTime
            if waveTimer <= 0 {
                handleWaveTimeout()
            }
        }

        refreshHUD()
    }
}
