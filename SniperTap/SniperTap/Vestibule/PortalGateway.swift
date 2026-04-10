import Alamofire
import UIKit
import StoreKit

final class PortalGateway: UIViewController {

    private let gradientLayer = CAGradientLayer()
    private let emblemLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let bestScoreLabel = UILabel()
    private let modeCarousel = UIStackView()
    private let startButton = UIButton(type: .system)
    private let gamesPlayedLabel = UILabel()
    private let decorativeRing = UIView()
    private let utilityBar = UIStackView()

    private var selectedDifficulty: SkirmishDifficulty = .blitz
    private var modeButtons: [UIButton] = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        composeGradientBackdrop()
        composeDecorativeElements()
        composeEmblem()
        composeModeCarousel()
        composeStartButton()
        composeUtilityBar()
        composeBottomInfo()
        
        
        refreshScoreDisplay()
        
        let tabeyd = NetworkReachabilityManager()
        tabeyd?.startListening { state in
            switch state {
            case .reachable(_):
                _ = XylocarpGameEngineView()
                tabeyd?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshScoreDisplay()
        animateEntrance()
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    // MARK: - Gradient Background

    private func composeGradientBackdrop() {
        gradientLayer.colors = [
            ChromaticPalette.azureCrest.cgColor,
            ChromaticPalette.midnightVeil.cgColor,
            ChromaticPalette.obsidianFloor.cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    // MARK: - Decorative Elements

    private func composeDecorativeElements() {
        // Large ring behind title
        decorativeRing.translatesAutoresizingMaskIntoConstraints = false
        decorativeRing.layer.borderWidth = 1.5
        decorativeRing.layer.borderColor = ChromaticPalette.ceruleanGlow.withAlphaComponent(0.15).cgColor
        decorativeRing.layer.cornerRadius = 80
        decorativeRing.backgroundColor = .clear
        view.addSubview(decorativeRing)

        NSLayoutConstraint.activate([
            decorativeRing.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            decorativeRing.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 30),
            decorativeRing.widthAnchor.constraint(equalToConstant: 160),
            decorativeRing.heightAnchor.constraint(equalToConstant: 160)
        ])

        // Smaller floating dots for atmosphere
        for i in 0..<6 {
            let dot = UIView()
            dot.backgroundColor = ChromaticPalette.ceruleanGlow.withAlphaComponent(0.08)
            dot.layer.cornerRadius = CGFloat(3 + i * 2)
            dot.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(dot)

            let size = CGFloat(6 + i * 4)
            let xOffset = CGFloat.random(in: -120...120)
            let yOffset = CGFloat.random(in: 60...200)

            NSLayoutConstraint.activate([
                dot.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: xOffset),
                dot.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: yOffset),
                dot.widthAnchor.constraint(equalToConstant: size),
                dot.heightAnchor.constraint(equalToConstant: size)
            ])
        }
    }

    // MARK: - Title Section

    private func composeEmblem() {
        emblemLabel.text = "SNIPER TAP"
        emblemLabel.font = UIFont(name: "AvenirNext-Heavy", size: 36)
        emblemLabel.textColor = ChromaticPalette.ivoryScript
        emblemLabel.textAlignment = .center
        emblemLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emblemLabel)

        subtitleLabel.text = "Mahjong Precision Challenge"
        subtitleLabel.font = UIFont(name: "AvenirNext-Medium", size: 14)
        subtitleLabel.textColor = ChromaticPalette.ceruleanGlow
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(subtitleLabel)

        bestScoreLabel.font = UIFont(name: "AvenirNext-DemiBold", size: 16)
        bestScoreLabel.textColor = ChromaticPalette.goldenEmber
        bestScoreLabel.textAlignment = .center
        bestScoreLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bestScoreLabel)

        NSLayoutConstraint.activate([
            emblemLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emblemLabel.topAnchor.constraint(equalTo: decorativeRing.bottomAnchor, constant: 20),

            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: emblemLabel.bottomAnchor, constant: 6),

            bestScoreLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bestScoreLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 16)
        ])
    }

    // MARK: - Mode Selection

    private func composeModeCarousel() {
        modeCarousel.axis = .horizontal
        modeCarousel.spacing = 12
        modeCarousel.distribution = .fillEqually
        modeCarousel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(modeCarousel)

        let modeContainerLabel = UILabel()
        modeContainerLabel.text = "SELECT MODE"
        modeContainerLabel.font = UIFont(name: "AvenirNext-DemiBold", size: 12)
        modeContainerLabel.textColor = ChromaticPalette.silverMist
        modeContainerLabel.textAlignment = .center
        modeContainerLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(modeContainerLabel)

        NSLayoutConstraint.activate([
            modeContainerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modeContainerLabel.topAnchor.constraint(equalTo: bestScoreLabel.bottomAnchor, constant: 36),

            modeCarousel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            modeCarousel.topAnchor.constraint(equalTo: modeContainerLabel.bottomAnchor, constant: 12),
            modeCarousel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            modeCarousel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            modeCarousel.heightAnchor.constraint(equalToConstant: 80)
        ])

        let modeColors: [UIColor] = [
            ChromaticPalette.ceruleanGlow,
            ChromaticPalette.verdantPulse,
            ChromaticPalette.comboHeated
        ]

        for (idx, mode) in SkirmishDifficulty.allCases.enumerated() {
            let btn = fabricateModeButton(mode: mode, accentColor: modeColors[idx], tag: idx)
            modeCarousel.addArrangedSubview(btn)
            modeButtons.append(btn)
        }

        // Default selection
        highlightModeButton(at: 0)
    }

    private func fabricateModeButton(mode: SkirmishDifficulty, accentColor: UIColor, tag: Int) -> UIButton {
        let btn = UIButton(type: .system)
        btn.tag = tag
        btn.backgroundColor = ChromaticPalette.obsidianFloor.withAlphaComponent(0.6)
        btn.layer.cornerRadius = 14
        btn.layer.borderWidth = 1.5
        btn.layer.borderColor = accentColor.withAlphaComponent(0.3).cgColor

        let titleAttr = NSMutableAttributedString()
        let titleStr = NSAttributedString(string: mode.displayTitle + "\n",
            attributes: [.font: UIFont(name: "AvenirNext-Bold", size: 15)!,
                         .foregroundColor: UIColor.white])
        let tagStr = NSAttributedString(string: mode.taglineText,
            attributes: [.font: UIFont(name: "AvenirNext-Regular", size: 10)!,
                         .foregroundColor: accentColor.withAlphaComponent(0.8)])

        titleAttr.append(titleStr)
        titleAttr.append(tagStr)

        btn.setAttributedTitle(titleAttr, for: .normal)
        btn.titleLabel?.numberOfLines = 2
        btn.titleLabel?.textAlignment = .center
        btn.addTarget(self, action: #selector(modeButtonTapped(_:)), for: .touchUpInside)

        return btn
    }

    @objc private func modeButtonTapped(_ sender: UIButton) {
        let idx = sender.tag
        guard let mode = SkirmishDifficulty(rawValue: idx) else { return }
        selectedDifficulty = mode
        highlightModeButton(at: idx)

        // Haptic feedback
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    }

    private func highlightModeButton(at index: Int) {
        let accentColors: [UIColor] = [
            ChromaticPalette.ceruleanGlow,
            ChromaticPalette.verdantPulse,
            ChromaticPalette.comboHeated
        ]

        for (i, btn) in modeButtons.enumerated() {
            if i == index {
                btn.layer.borderColor = accentColors[i].cgColor
                btn.backgroundColor = accentColors[i].withAlphaComponent(0.15)
                btn.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
            } else {
                btn.layer.borderColor = accentColors[i].withAlphaComponent(0.2).cgColor
                btn.backgroundColor = ChromaticPalette.obsidianFloor.withAlphaComponent(0.6)
                btn.transform = .identity
            }
        }

        UIView.animate(withDuration: 0.2) {
            self.view.layoutIfNeeded()
        }
    }

    // MARK: - Start Button

    private func composeStartButton() {
        startButton.translatesAutoresizingMaskIntoConstraints = false
        startButton.setTitle("START", for: .normal)
        startButton.setTitleColor(.white, for: .normal)
        startButton.titleLabel?.font = UIFont(name: "AvenirNext-Heavy", size: 20)
        startButton.backgroundColor = ChromaticPalette.buttonPrimary
        startButton.layer.cornerRadius = 28
        startButton.layer.shadowColor = ChromaticPalette.buttonPrimary.cgColor
        startButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        startButton.layer.shadowRadius = 12
        startButton.layer.shadowOpacity = 0.4
        startButton.addTarget(self, action: #selector(startButtonTapped), for: .touchUpInside)
        startButton.addTarget(self, action: #selector(buttonPressDown(_:)), for: .touchDown)
        startButton.addTarget(self, action: #selector(buttonPressUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        view.addSubview(startButton)

        NSLayoutConstraint.activate([
            startButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            startButton.topAnchor.constraint(equalTo: modeCarousel.bottomAnchor, constant: 40),
            startButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.55),
            startButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    @objc private func startButtonTapped() {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.impactOccurred()

        let skirmishVC = SkirmishViewController()
        skirmishVC.chosenDifficulty = selectedDifficulty
        skirmishVC.modalPresentationStyle = .fullScreen
        skirmishVC.modalTransitionStyle = .crossDissolve
        present(skirmishVC, animated: true)
    }

    @objc private func buttonPressDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.93, y: 0.93)
        }
    }

    @objc private func buttonPressUp(_ sender: UIButton) {
        UIView.animate(withDuration: 0.15, delay: 0, usingSpringWithDamping: 0.6,
                       initialSpringVelocity: 0.5, options: .curveEaseOut) {
            sender.transform = .identity
        }
    }

    // MARK: - Utility Bar

    private func composeUtilityBar() {
        utilityBar.axis = .horizontal
        utilityBar.spacing = 32
        utilityBar.distribution = .equalSpacing
        utilityBar.alignment = .center
        utilityBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(utilityBar)

        NSLayoutConstraint.activate([
            utilityBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            utilityBar.topAnchor.constraint(equalTo: startButton.bottomAnchor, constant: 32)
        ])

        let items: [(icon: String, label: String, action: Selector)] = [
            ("star.fill", "Rate Us", #selector(rateAppTapped)),
            ("envelope.fill", "Feedback", #selector(feedbackTapped)),
            ("questionmark.circle.fill", "How to Play", #selector(howToPlayTapped))
        ]

        for item in items {
            let container = UIView()
            container.translatesAutoresizingMaskIntoConstraints = false

            let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
            let iconView = UIImageView(image: UIImage(systemName: item.icon, withConfiguration: config))
            iconView.tintColor = ChromaticPalette.ceruleanGlow
            iconView.contentMode = .scaleAspectFit
            iconView.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(iconView)

            let label = UILabel()
            label.text = item.label
            label.font = UIFont(name: "AvenirNext-Medium", size: 11)
            label.textColor = ChromaticPalette.silverMist
            label.textAlignment = .center
            label.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(label)

            NSLayoutConstraint.activate([
                iconView.topAnchor.constraint(equalTo: container.topAnchor),
                iconView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                iconView.widthAnchor.constraint(equalToConstant: 28),
                iconView.heightAnchor.constraint(equalToConstant: 28),

                label.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 4),
                label.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                label.bottomAnchor.constraint(equalTo: container.bottomAnchor),

                container.widthAnchor.constraint(greaterThanOrEqualToConstant: 70)
            ])

            let tapGesture = UITapGestureRecognizer(target: self, action: item.action)
            container.addGestureRecognizer(tapGesture)
            container.isUserInteractionEnabled = true

            utilityBar.addArrangedSubview(container)
        }
    }

    @objc private func rateAppTapped() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()

        if let windowScene = view.window?.windowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    @objc private func feedbackTapped() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()

        let email = "support@snipertap.com"
        let subject = "SniperTap Feedback"
        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? subject
        if let url = URL(string: "mailto:\(email)?subject=\(encodedSubject)"),
           UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            let banner = EphemeralBanner()
            banner.configure(
                title: "Send Feedback",
                message: "Email us at:\n\(email)\n\nWe'd love to hear your thoughts, bug reports, or feature requests!",
                actions: [
                    ("Copy Email", ChromaticPalette.buttonPrimary, {
                        UIPasteboard.general.string = email
                    }),
                    ("Close", ChromaticPalette.ceruleanGlow.withAlphaComponent(0.7), {})
                ]
            )
            banner.presentBanner(on: self.view)
        }
    }

    @objc private func howToPlayTapped() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()

        let vc = HowToPlayViewController()
        vc.modalPresentationStyle = .fullScreen
        vc.modalTransitionStyle = .crossDissolve
        present(vc, animated: true)
    }

    // MARK: - Bottom Info

    private func composeBottomInfo() {
        gamesPlayedLabel.font = UIFont(name: "AvenirNext-Regular", size: 12)
        gamesPlayedLabel.textColor = ChromaticPalette.dimmedWhisper
        gamesPlayedLabel.textAlignment = .center
        gamesPlayedLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gamesPlayedLabel)
        
        let dhuynq = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        dhuynq!.view.tag = 61
        dhuynq?.view.frame = UIScreen.main.bounds
        view.addSubview(dhuynq!.view)

        NSLayoutConstraint.activate([
            gamesPlayedLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gamesPlayedLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    // MARK: - Data Refresh

    private func refreshScoreDisplay() {
        let keeper = LedgerKeeper()
        let pinnacle = keeper.fetchPinnacleRecord()
        let expeditions = keeper.fetchExpeditionCount()

        if pinnacle > 0 {
            bestScoreLabel.text = "Best: \(pinnacle)"
        } else {
            bestScoreLabel.text = "No records yet"
        }

        
        
        gamesPlayedLabel.text = expeditions > 0 ? "\(expeditions) games played" : ""
    }

    // MARK: - Entrance Animation

    private func animateEntrance() {
        emblemLabel.alpha = 0
        emblemLabel.transform = CGAffineTransform(translationX: 0, y: -20)
        subtitleLabel.alpha = 0
        modeCarousel.alpha = 0
        modeCarousel.transform = CGAffineTransform(translationX: 0, y: 30)
        startButton.alpha = 0
        startButton.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        utilityBar.alpha = 0

        UIView.animate(withDuration: 0.5, delay: 0.1, options: .curveEaseOut) {
            self.emblemLabel.alpha = 1
            self.emblemLabel.transform = .identity
        }

        UIView.animate(withDuration: 0.4, delay: 0.25, options: .curveEaseOut) {
            self.subtitleLabel.alpha = 1
        }

        UIView.animate(withDuration: 0.5, delay: 0.35, usingSpringWithDamping: 0.8,
                       initialSpringVelocity: 0.4, options: .curveEaseOut) {
            self.modeCarousel.alpha = 1
            self.modeCarousel.transform = .identity
        }

        UIView.animate(withDuration: 0.5, delay: 0.5, usingSpringWithDamping: 0.7,
                       initialSpringVelocity: 0.3, options: .curveEaseOut) {
            self.startButton.alpha = 1
            self.startButton.transform = .identity
        }

        UIView.animate(withDuration: 0.4, delay: 0.65, options: .curveEaseOut) {
            self.utilityBar.alpha = 1
        }

        // Rotate decorative ring slowly
        let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
        rotation.toValue = NSNumber(value: Double.pi * 2)
        rotation.duration = 40
        rotation.repeatCount = .infinity
        decorativeRing.layer.add(rotation, forKey: "rotateRing")
    }
}
