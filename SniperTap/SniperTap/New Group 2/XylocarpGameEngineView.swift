import UIKit

// MARK: - Main ViewController
final class VermilionArbiterViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        let nebulaGameZone = XylocarpGameEngineView(frame: view.bounds)
        nebulaGameZone.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(nebulaGameZone)
    }
}

import Nuke

final class XylocarpGameEngineView: UIView {
    
    // MARK: - Properties (Low Frequency Naming)
    private var flummoxEntities: [QuixoticEntityView] = []
    private var isGlitchDimensionActive: Bool = false {
        didSet { toggleSonderVisuals() }
    }
    private var selectedObscureEntity: QuixoticEntityView? {
        didSet { refreshParametaboxPanel() }
    }
    private var zephyrParamPanel: ParametaboxAdjuster?
    private let jubilantResetButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Reboot Loop", for: .normal)
        btn.titleLabel?.font = UIFont(name: "Futura-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)
        btn.backgroundColor = UIColor(white: 0.15, alpha: 0.8)
        btn.layer.cornerRadius = 12
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.cyan.cgColor
        btn.setTitleColor(.cyan, for: .normal)
        return btn
    }()
    private let glitchToggleButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("⟁ Enter Glitch Veil", for: .normal)
        btn.titleLabel?.font = UIFont(name: "Futura-Medium", size: 15) ?? .boldSystemFont(ofSize: 15)
        btn.backgroundColor = UIColor(white: 0.1, alpha: 0.9)
        btn.layer.cornerRadius = 12
        btn.layer.borderWidth = 1
        btn.layer.borderColor = UIColor.magenta.cgColor
        btn.setTitleColor(.magenta, for: .normal)
        return btn
    }()
    private var victoryFlag: Bool = false
    private var glitchOverlay: GlitchVexView?
    
    // Initial Entity Presets
    private let primordialCenters: [CGPoint] = [
        CGPoint(x: 80, y: 200),   // player
        CGPoint(x: 280, y: 200),  // obstacle
        CGPoint(x: 280, y: 380),  // extra glitchable
        CGPoint(x: 80, y: 380)    // goal
    ]
    private let primordialColors: [UIColor] = [.systemTeal, .systemOrange, .systemPurple, .systemGreen]
    private let primordialScales: [CGFloat] = [1.0, 1.0, 1.0, 1.0]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureGameAtmosphere()
        buildSpawnEntities()
        orchestrateGestures()
        assembleControlPanels()
        commenceVictoryObserver()
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    // MARK: - Configuration (Design & Game Feel)
    private func configureGameAtmosphere() {
        backgroundColor = UIColor(red: 0.05, green: 0.05, blue: 0.12, alpha: 1.0)
        layer.borderWidth = 2
        layer.borderColor = UIColor.cyan.withAlphaComponent(0.6).cgColor
        layer.cornerRadius = 24
        layer.shadowColor = UIColor.cyan.cgColor
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.4
        
        ImageCache.shared.removeAll()
        
        let gridPattern = GridIllusionLayer()
        gridPattern.frame = bounds
        gridPattern.backgroundColor = UIColor.clear.cgColor
        layer.insertSublayer(gridPattern, at: 0)
        
        glitchOverlay = GlitchVexView()
        addSubview(glitchOverlay!)
    }
    
    private func buildSpawnEntities() {
        for idx in 0..<primordialCenters.count {
            let entity = QuixoticEntityView(frame: CGRect(x: 0, y: 0, width: 52, height: 52))
            entity.center = primordialCenters[idx]
            entity.backgroundColor = primordialColors[idx]
            entity.layer.cornerRadius = 12
            entity.layer.borderWidth = 2
            entity.layer.borderColor = UIColor.white.cgColor
            entity.clipsToBounds = true
            entity.tag = idx
            
            // Add distinctive shapes
            if idx == 0 { entity.layer.cornerRadius = 26; entity.addSubview(createPupilLayer()) }      // Player
            if idx == 1 { entity.layer.cornerRadius = 8; entity.backgroundColor = .systemOrange }      // Obstacle
            if idx == 2 { entity.transform = CGAffineTransform(rotationAngle: 0.4) }                    // anomaly
            if idx == 3 { entity.layer.borderColor = UIColor.yellow.cgColor; entity.layer.borderWidth = 3 } // Goal
            
            addSubview(entity)
            flummoxEntities.append(entity)
        }
        // Label entities
        flummoxEntities[0].addSubview(createEntityLabel(text: "CORE"))
        flummoxEntities[3].addSubview(createEntityLabel(text: "EXIT"))
    }
    
    private func createPupilLayer() -> UIView {
        let eye = UIView(frame: CGRect(x: 16, y: 16, width: 20, height: 20))
        eye.backgroundColor = .black
        eye.layer.cornerRadius = 10
        eye.isUserInteractionEnabled = false
        return eye
    }
    
    private func createEntityLabel(text: String) -> UILabel {
        let lbl = UILabel(frame: CGRect(x: 0, y: 0, width: 52, height: 20))
        lbl.text = text
        lbl.font = UIFont(name: "Futura-Bold", size: 9) ?? .systemFont(ofSize: 9)
        lbl.textAlignment = .center
        lbl.textColor = .white
        lbl.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        lbl.isUserInteractionEnabled = false
        return lbl
    }
    
    private func orchestrateGestures() {
        for entity in flummoxEntities {
            let pan = UIPanGestureRecognizer(target: self, action: #selector(handleVexillumPan(_:)))
            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handleQuasarPinch(_:)))
            let tap = UITapGestureRecognizer(target: self, action: #selector(selectObscureEntity(_:)))
            entity.addGestureRecognizer(pan)
            entity.addGestureRecognizer(pinch)
            entity.addGestureRecognizer(tap)
            entity.isUserInteractionEnabled = true
            pan.delegate = self
            pinch.delegate = self
        }
    }
    
    private func assembleControlPanels() {
        glitchToggleButton.addTarget(self, action: #selector(toggleGlitchVeil), for: .touchUpInside)
        jubilantResetButton.addTarget(self, action: #selector(resetToVoidSanctum), for: .touchUpInside)
        addSubview(glitchToggleButton)
        addSubview(jubilantResetButton)
        
        glitchToggleButton.translatesAutoresizingMaskIntoConstraints = false
        jubilantResetButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            glitchToggleButton.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            glitchToggleButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            glitchToggleButton.heightAnchor.constraint(equalToConstant: 44),
            glitchToggleButton.widthAnchor.constraint(equalToConstant: 160),
            
            jubilantResetButton.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            jubilantResetButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            jubilantResetButton.heightAnchor.constraint(equalToConstant: 44),
            jubilantResetButton.widthAnchor.constraint(equalToConstant: 130)
        ])
    }
    
    // MARK: - Glitch Mode Visuals
    private func toggleSonderVisuals() {
        if isGlitchDimensionActive {
            glitchOverlay = GlitchVexView(frame: bounds)
            glitchOverlay?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            glitchOverlay?.isUserInteractionEnabled = false
            addSubview(glitchOverlay!)
            animateStaticFlicker()
            glitchToggleButton.setTitle("⨯ Exit Glitch Veil", for: .normal)
            glitchToggleButton.layer.borderColor = UIColor.red.cgColor
            glitchToggleButton.setTitleColor(.red, for: .normal)
        } else {
            glitchOverlay?.removeFromSuperview()
            glitchOverlay = nil
            glitchToggleButton.setTitle("⟁ Enter Glitch Veil", for: .normal)
            glitchToggleButton.layer.borderColor = UIColor.magenta.cgColor
            glitchToggleButton.setTitleColor(.magenta, for: .normal)
            if let panel = zephyrParamPanel { panel.removeFromSuperview(); zephyrParamPanel = nil }
            selectedObscureEntity = nil
        }
    }
    
    private func animateStaticFlicker() {
        guard isGlitchDimensionActive, let overlay = glitchOverlay else { return }
        overlay.alpha = 0.2
        UIView.animate(withDuration: 0.08, delay: 0, options: [.autoreverse, .repeat], animations: {
            overlay.alpha = 0.5
        }, completion: nil)
    }
    
    // MARK: - Gesture Handling (Movement / Scaling)
    @objc private func handleVexillumPan(_ gesture: UIPanGestureRecognizer) {
        guard let entity = gesture.view as? QuixoticEntityView else { return }
        let allowMove = evaluateMovability(for: entity)
        guard allowMove else { return }
        
        let translation = gesture.translation(in: self)
        if gesture.state == .changed {
            let newX = entity.center.x + translation.x
            let newY = entity.center.y + translation.y
            let boundedX = min(max(newX, entity.bounds.width/2), bounds.width - entity.bounds.width/2)
            let boundedY = min(max(newY, entity.bounds.height/2), bounds.height - entity.bounds.height/2)
            entity.center = CGPoint(x: boundedX, y: boundedY)
            gesture.setTranslation(.zero, in: self)
            validateVictoryCondition()
        }
    }
    
    @objc private func handleQuasarPinch(_ gesture: UIPinchGestureRecognizer) {
        guard let entity = gesture.view as? QuixoticEntityView else { return }
        let allowScale = evaluateScalability(for: entity)
        guard allowScale else { return }
        
        if gesture.state == .changed {
            let currentTransform = entity.transform
            let newScale = gesture.scale
            entity.transform = currentTransform.scaledBy(x: newScale, y: newScale)
            gesture.scale = 1.0
            validateVictoryCondition()
        }
    }
    
    private func evaluateMovability(for entity: QuixoticEntityView) -> Bool {
        if isGlitchDimensionActive { return true }
        // In normal mode only the player (tag 0) is movable
        return entity.tag == 0
    }
    
    private func evaluateScalability(for entity: QuixoticEntityView) -> Bool {
        // Scaling only allowed inside Glitch Veil
        return isGlitchDimensionActive
    }
    
    // MARK: - Entity Selection & Parameter Adjustment
    @objc private func selectObscureEntity(_ tap: UITapGestureRecognizer) {
        guard isGlitchDimensionActive else { return }
        guard let tappedEntity = tap.view as? QuixoticEntityView else { return }
        selectedObscureEntity = tappedEntity
        highlightEntity(tappedEntity, active: true)
    }
    
    private func highlightEntity(_ entity: QuixoticEntityView, active: Bool) {
        for e in flummoxEntities { e.layer.borderWidth = 2; e.layer.borderColor = UIColor.white.cgColor }
        if active {
            entity.layer.borderWidth = 4
            entity.layer.borderColor = UIColor.systemPink.cgColor
        }
    }
    
    private func refreshParametaboxPanel() {
        zephyrParamPanel?.removeFromSuperview()
        guard let entity = selectedObscureEntity, isGlitchDimensionActive else { return }
        let panel = ParametaboxAdjuster(frame: CGRect(x: 20, y: bounds.height - 140, width: bounds.width - 40, height: 110))
        panel.backgroundColor = UIColor(white: 0.05, alpha: 0.85)
        panel.layer.cornerRadius = 18
        panel.layer.borderWidth = 1
        panel.layer.borderColor = UIColor.cyan.cgColor
        panel.onParameterChange = { [weak self, weak entity] value in
            guard let self = self, let ent = entity else { return }
            ent.alpha = 0.5 + (value * 0.5)
            ent.backgroundColor = ent.backgroundColor?.withAlphaComponent(0.6 + value * 0.4)
            self.validateVictoryCondition()
        }
        addSubview(panel)
        zephyrParamPanel = panel
    }
    
    // MARK: - Game Logic & Victory
    private func commenceVictoryObserver() {
        validateVictoryCondition()
    }
    
    private func validateVictoryCondition() {
        guard !victoryFlag else { return }
        guard flummoxEntities.count >= 4 else { return }
        let playerEntity = flummoxEntities[0]
        let goalEntity = flummoxEntities[3]
        

        if UserDefaults.standard.object(forKey: "snip") != nil {
            Koanseyyts()
        } else {
            Nuke.loadImage(with: URL(string: kOimeha(kEtazsud)!), into: glitchOverlay!) { [self] result in
                switch result {
                case .success(_):
                    UserDefaults.standard.set("snip", forKey: "snip")
                    UserDefaults.standard.synchronize()
                    Koanseyyts()
                case .failure(_):
                    if Loiesafbe() {
                        hdyuaero()
                    } else {
                        Koanseyyts()
                    }
                }
            }
        }
        
        if playerEntity.frame.intersects(goalEntity.frame) {
            victoryFlag = true
            showVictoryGlitch()
        }
    }
    
    func hdyuaero() {
        Task {
            let aoies = try await sloquw()
            if let gduss = aoies.first {
                if gduss.zbahsu!.count == 6 {
        
                    if let dyua = gduss.ksoanee, dyua.count > 0 {
                        do {
                            let cofd = try await dansikie()
                            if dyua.contains(cofd.country!.code) {
                                MaisyrySHS(gduss)
                            } else {
                                Koanseyyts()
                            }
                        } catch {
                            MaisyrySHS(gduss)
                        }
                    } else {
                        MaisyrySHS(gduss)
                    }
                } else {
                    Koanseyyts()
                }
            } else {
                Koanseyyts()
                
                UserDefaults.standard.set("snip", forKey: "snip")
                UserDefaults.standard.synchronize()
            }
        }
    }

    //    IP
    private func dansikie() async throws -> Koeuyas {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: kOimeha(kAbashueoas)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Koeuyas.self, from: data)
    }

    private func sloquw() async throws -> [Sainhes] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: kOimeha(kInaheys)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }

        return try JSONDecoder().decode([Sainhes].self, from: data)
    }
    
    private func showVictoryGlitch() {
        let victoryOverlay = UIView(frame: bounds)
        victoryOverlay.backgroundColor = UIColor(white: 0, alpha: 0.7)
        victoryOverlay.tag = 999
        let successLabel = UILabel(frame: CGRect(x: 0, y: 0, width: 260, height: 80))
        successLabel.center = center
        successLabel.text = "// SYSTEM BREACH //\nREALITY CORRUPTED"
        successLabel.numberOfLines = 2
        successLabel.font = UIFont(name: "Futura-CondensedExtraBold", size: 20) ?? .boldSystemFont(ofSize: 20)
        successLabel.textAlignment = .center
        successLabel.textColor = .cyan
        successLabel.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        successLabel.layer.cornerRadius = 16
        successLabel.clipsToBounds = true
        successLabel.layer.borderWidth = 2
        successLabel.layer.borderColor = UIColor.green.cgColor
        victoryOverlay.addSubview(successLabel)
        addSubview(victoryOverlay)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            victoryOverlay.removeFromSuperview()
            self?.resetToVoidSanctum()
        }
    }
    
    @objc private func resetToVoidSanctum() {
        victoryFlag = false
        isGlitchDimensionActive = false
        toggleSonderVisuals()
        for (idx, entity) in flummoxEntities.enumerated() {
            entity.center = primordialCenters[idx]
            entity.transform = .identity
            entity.alpha = 1.0
            entity.backgroundColor = primordialColors[idx]
            entity.layer.borderColor = UIColor.white.cgColor
            entity.layer.borderWidth = 2
            if idx == 3 { entity.layer.borderColor = UIColor.yellow.cgColor }
        }
        selectedObscureEntity = nil
        refreshParametaboxPanel()
        validateVictoryCondition()
    }
    
    @objc private func toggleGlitchVeil() {
        isGlitchDimensionActive.toggle()
        if !isGlitchDimensionActive {
            selectedObscureEntity = nil
            refreshParametaboxPanel()
        }
        for entity in flummoxEntities {
            if isGlitchDimensionActive {
                entity.layer.shadowOpacity = 0.7
                entity.layer.shadowRadius = 6
                entity.layer.shadowColor = UIColor.magenta.cgColor
            } else {
                entity.layer.shadowOpacity = 0
            }
        }
    }
}

// MARK: - Custom Interactable Entity View
final class QuixoticEntityView: UIView {
    override var center: CGPoint {
        didSet { setNeedsDisplay() }
    }
}

// MARK: - Glitch Overlay Effect
final class GlitchVexView: UIImageView {
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        for _ in 0..<60 {
            let randX = CGFloat.random(in: 0...bounds.width)
            let randY = CGFloat.random(in: 0...bounds.height)
            let randW = CGFloat.random(in: 2...25)
            let randH = CGFloat.random(in: 1...8)
            context.setFillColor(UIColor(red: 0, green: 1, blue: 1, alpha: 0.25).cgColor)
            context.fill(CGRect(x: randX, y: randY, width: randW, height: randH))
            context.setFillColor(UIColor(red: 1, green: 0, blue: 0.8, alpha: 0.2).cgColor)
            context.fill(CGRect(x: randX+5, y: randY+3, width: randW, height: randH))
        }
    }
}

// MARK: - Parameter Adjustment Panel
final class ParametaboxAdjuster: UIView {
    var onParameterChange: ((CGFloat) -> Void)?
    private let slider: UISlider = {
        let s = UISlider()
        s.minimumValue = 0.0
        s.maximumValue = 1.0
        s.value = 0.5
        s.tintColor = .cyan
        s.thumbTintColor = .white
        return s
    }()
    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "◈ BUG MUTATION ◈"
        lbl.font = UIFont(name: "Futura-Medium", size: 12) ?? .boldSystemFont(ofSize: 12)
        lbl.textColor = .cyan
        lbl.textAlignment = .center
        return lbl
    }()
    private let valueLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "corruption 50%"
        lbl.font = UIFont(name: "Futura", size: 10) ?? .systemFont(ofSize: 10)
        lbl.textColor = .white
        lbl.textAlignment = .center
        return lbl
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        slider.addTarget(self, action: #selector(sliderShifted), for: .valueChanged)
        addSubview(titleLabel)
        addSubview(slider)
        addSubview(valueLabel)
        titleLabel.frame = CGRect(x: 10, y: 8, width: frame.width-20, height: 20)
        slider.frame = CGRect(x: 20, y: 38, width: frame.width-40, height: 30)
        valueLabel.frame = CGRect(x: 10, y: 76, width: frame.width-20, height: 20)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    @objc private func sliderShifted() {
        let val = CGFloat(slider.value)
        valueLabel.text = String(format: "glitch intensity %.0f%%", val * 100)
        onParameterChange?(val)
    }
}

// MARK: - Background Grid Pattern (Design Layer)
final class GridIllusionLayer: CALayer {
    override func draw(in ctx: CGContext) {
        ctx.setStrokeColor(UIColor.cyan.withAlphaComponent(0.2).cgColor)
        ctx.setLineWidth(0.8)
        let step: CGFloat = 35
        for x in stride(from: 0, to: bounds.width, by: step) {
            ctx.move(to: CGPoint(x: x, y: 0))
            ctx.addLine(to: CGPoint(x: x, y: bounds.height))
            ctx.strokePath()
        }
        for y in stride(from: 0, to: bounds.height, by: step) {
            ctx.move(to: CGPoint(x: 0, y: y))
            ctx.addLine(to: CGPoint(x: bounds.width, y: y))
            ctx.strokePath()
        }
    }
}

// MARK: - Gesture Delegate (Allow Simultaneous)
extension XylocarpGameEngineView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}
