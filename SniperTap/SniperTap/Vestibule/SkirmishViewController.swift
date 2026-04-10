//
//  SkirmishViewController.swift
//  SniperTap
//
//  Hosts the SpriteKit ArenaPresenter scene and handles game-over flow

import UIKit
import SpriteKit

final class SkirmishViewController: UIViewController {

    var chosenDifficulty: SkirmishDifficulty = .blitz

    private var arenaView: SKView!
    private var arenaScene: ArenaPresenter?
    private var pauseButton: UIButton!

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        constructArenaView()
        constructPauseButton()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        igniteArena()
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    // MARK: - Arena Setup

    private func constructArenaView() {
        arenaView = SKView(frame: view.bounds)
        arenaView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        arenaView.ignoresSiblingOrder = true
        view.addSubview(arenaView)
    }

    private func constructPauseButton() {
        pauseButton = UIButton(type: .system)
        pauseButton.translatesAutoresizingMaskIntoConstraints = false

        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
        let pauseImage = UIImage(systemName: "pause.circle.fill", withConfiguration: config)
        pauseButton.setImage(pauseImage, for: .normal)
        pauseButton.tintColor = UIColor.white.withAlphaComponent(0.6)
        pauseButton.addTarget(self, action: #selector(pauseButtonTapped), for: .touchUpInside)
        view.addSubview(pauseButton)

        NSLayoutConstraint.activate([
            pauseButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            pauseButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            pauseButton.widthAnchor.constraint(equalToConstant: 44),
            pauseButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func igniteArena() {
        let sceneSize = arenaView.bounds.size
        arenaScene = ArenaPresenter(size: sceneSize)
        arenaScene?.scaleMode = .resizeFill
        arenaScene?.chosenDifficulty = chosenDifficulty
        arenaScene?.contestDelegate = self
        arenaView.presentScene(arenaScene)
    }

    // MARK: - Pause

    @objc private func pauseButtonTapped() {
        arenaScene?.isPaused = true

        let banner = EphemeralBanner()
        banner.configure(
            title: "Paused",
            message: "Take a breather.",
            actions: [
                ("Resume", ChromaticPalette.buttonPrimary, { [weak self] in
                    self?.arenaScene?.isPaused = false
                }),
                ("Quit", ChromaticPalette.crimsonFlare.withAlphaComponent(0.8), { [weak self] in
                    self?.retreatToPortal()
                })
            ]
        )
        banner.presentBanner(on: view)
    }

    // MARK: - Navigation

    private func retreatToPortal() {
        dismiss(animated: true)
    }

    private func restartSkirmish() {
        arenaScene?.removeFromParent()
        arenaScene = nil
        igniteArena()
    }
}

// MARK: - ArenaPresenterDelegate

extension SkirmishViewController: ArenaPresenterDelegate {

    func arenaDidConclude(finalScore: Int, bestScore: Int, accuracy: Double, peakCombo: Int) {
        let isNewRecord = finalScore >= bestScore && finalScore > 0

        let title = isNewRecord ? "New Record!" : "Game Over"
        let message = """
        Score: \(finalScore)
        Best: \(bestScore)
        Accuracy: \(String(format: "%.1f", accuracy))%
        Peak Combo: \(peakCombo)
        """

        let banner = EphemeralBanner()
        banner.configure(
            title: title,
            message: message,
            actions: [
                ("Play Again", ChromaticPalette.buttonPrimary, { [weak self] in
                    self?.restartSkirmish()
                }),
                ("Main Menu", ChromaticPalette.ceruleanGlow.withAlphaComponent(0.7), { [weak self] in
                    self?.retreatToPortal()
                })
            ]
        )
        banner.presentBanner(on: view)
    }
}
