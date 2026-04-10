//
//  HowToPlayViewController.swift
//  SniperTap
//
//  Tutorial / How to Play screen

import UIKit

final class HowToPlayViewController: UIViewController {

    private let gradientLayer = CAGradientLayer()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let closeButton = UIButton(type: .system)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        composeBackground()
        composeCloseButton()
        composeScrollContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    // MARK: - Background

    private func composeBackground() {
        gradientLayer.colors = [
            ChromaticPalette.azureCrest.cgColor,
            ChromaticPalette.midnightVeil.cgColor,
            ChromaticPalette.obsidianFloor.cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        view.layer.insertSublayer(gradientLayer, at: 0)
    }

    // MARK: - Close Button

    private func composeCloseButton() {
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: config), for: .normal)
        closeButton.tintColor = ChromaticPalette.silverMist
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)

        NSLayoutConstraint.activate([
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    @objc private func closeTapped() {
        dismiss(animated: true)
    }

    // MARK: - Scroll Content

    private func composeScrollContent() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: closeButton.bottomAnchor, constant: 8),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        contentStack.axis = .vertical
        contentStack.spacing = 28
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 12),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 24),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -24),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -40),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -48)
        ])

        // Title
        let titleLabel = makeLabel(text: "How to Play", fontSize: 28, weight: "Heavy", color: ChromaticPalette.ivoryScript)
        titleLabel.textAlignment = .center
        contentStack.addArrangedSubview(titleLabel)

        // Sections
        addSection(
            icon: "scope",
            title: "Objective",
            body: "Each round presents a set of Mahjong tiles and a rule. Tap the correct tiles before time runs out to score points. The faster and more accurate you are, the higher your score!"
        )

        addSection(
            icon: "gamecontroller.fill",
            title: "Game Modes",
            body: """
            Blitz — 45 seconds of lightning-fast action. Tiles disappear quickly, so stay sharp!

            Cerebral — 75 seconds with more thinking time. Rules get trickier as you progress.

            Havoc — 60 seconds of pure chaos. Expect the unexpected!
            """
        )

        addSection(
            icon: "list.bullet.clipboard",
            title: "Rules",
            body: """
            Each wave introduces a new rule:

            Tap a specific tile — e.g. "Tap all 5-Dot"

            Suit restriction — Tap only tiles of a certain suit (Dot, Char, or Bamboo)

            Paired tiles — Tap tiles that have a matching duplicate

            Sequence starters — Tap the first tile of 3 consecutive numbers in the same suit (e.g. tap 3 if 3-4-5 exist)

            Exclusion — Tap everything EXCEPT the specified tile (shown in red)

            Wind harvest — Tap all Wind tiles (East, South, West, North)
            """
        )

        addSection(
            icon: "square.grid.3x3.fill",
            title: "Tile Types",
            body: """
            Suited tiles — 3 suits (Dot, Char, Bamboo), numbered 1-9. These are the most common tiles.

            Wind tiles — East, South, West, North. Required for Wind Harvest rules.

            Bomb tiles (Honor) — Green, Red, White dragons. Tapping a bomb ends the game instantly! Avoid them at all costs.
            """
        )

        addSection(
            icon: "flame.fill",
            title: "Combo System",
            body: """
            Consecutive correct taps build your combo chain:

            5+ combo — 2x score multiplier
            10+ combo — 3x score multiplier
            20+ combo — FRENZY MODE! 5x multiplier with expanded tap radius and visual effects

            One wrong tap or hitting a bomb resets your combo to zero. Keep the chain alive!
            """
        )

        addSection(
            icon: "lightbulb.fill",
            title: "Tips",
            body: """
            Watch the timer — don't rush blindly, but don't wait too long either.

            Read the rule carefully — especially exclusion rules (red text means DON'T tap).

            Build combos early — the multiplier makes a huge difference in your final score.

            Avoid bombs — they end the game immediately. Learn to spot Honor tiles quickly.

            Tiles increase each wave — later waves have more tiles and shorter display times.
            """
        )
    }

    // MARK: - Helpers

    private func addSection(icon: String, title: String, body: String) {
        let container = UIView()
        container.backgroundColor = ChromaticPalette.obsidianFloor.withAlphaComponent(0.5)
        container.layer.cornerRadius = 14
        container.layer.borderWidth = 1
        container.layer.borderColor = ChromaticPalette.ceruleanGlow.withAlphaComponent(0.15).cgColor

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])

        // Header row with icon + title
        let headerStack = UIStackView()
        headerStack.axis = .horizontal
        headerStack.spacing = 8
        headerStack.alignment = .center

        let iconView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        iconView.image = UIImage(systemName: icon, withConfiguration: config)
        iconView.tintColor = ChromaticPalette.ceruleanGlow
        iconView.contentMode = .scaleAspectFit
        iconView.widthAnchor.constraint(equalToConstant: 24).isActive = true
        iconView.heightAnchor.constraint(equalToConstant: 24).isActive = true

        let titleLabel = makeLabel(text: title, fontSize: 18, weight: "Bold", color: ChromaticPalette.goldenEmber)

        headerStack.addArrangedSubview(iconView)
        headerStack.addArrangedSubview(titleLabel)

        let bodyLabel = makeLabel(text: body, fontSize: 14, weight: "Regular", color: ChromaticPalette.silverMist)
        bodyLabel.numberOfLines = 0

        stack.addArrangedSubview(headerStack)
        stack.addArrangedSubview(bodyLabel)

        contentStack.addArrangedSubview(container)
    }

    private func makeLabel(text: String, fontSize: CGFloat, weight: String, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont(name: "AvenirNext-\(weight)", size: fontSize)
        label.textColor = color
        label.numberOfLines = 0
        return label
    }
}
