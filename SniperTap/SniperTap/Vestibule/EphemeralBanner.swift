//
//  EphemeralBanner.swift
//  SniperTap
//
//  Custom popup dialog replacing system alerts — stylized with game aesthetics

import UIKit

final class EphemeralBanner: UIView {

    // MARK: - Subviews

    private let curtainView = UIView()
    private let cardPanel = UIView()
    private let titleInscription = UILabel()
    private let messageInscription = UILabel()
    private let actionStack = UIStackView()
    private let decorativeBar = UIView()

    private var actionHandlers: [() -> Void] = []

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        arrangeComponents()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    private func arrangeComponents() {
        // Full-screen curtain
        curtainView.backgroundColor = ChromaticPalette.scrimCurtain
        curtainView.alpha = 0
        curtainView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(curtainView)

        NSLayoutConstraint.activate([
            curtainView.topAnchor.constraint(equalTo: topAnchor),
            curtainView.leadingAnchor.constraint(equalTo: leadingAnchor),
            curtainView.trailingAnchor.constraint(equalTo: trailingAnchor),
            curtainView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        // Card panel
        cardPanel.backgroundColor = ChromaticPalette.midnightVeil
        cardPanel.layer.cornerRadius = 20
        cardPanel.layer.borderWidth = 1
        cardPanel.layer.borderColor = ChromaticPalette.ceruleanGlow.withAlphaComponent(0.3).cgColor
        cardPanel.clipsToBounds = true
        cardPanel.translatesAutoresizingMaskIntoConstraints = false
        cardPanel.alpha = 0
        cardPanel.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        addSubview(cardPanel)

        NSLayoutConstraint.activate([
            cardPanel.centerXAnchor.constraint(equalTo: centerXAnchor),
            cardPanel.centerYAnchor.constraint(equalTo: centerYAnchor),
            cardPanel.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.82),
            cardPanel.heightAnchor.constraint(greaterThanOrEqualToConstant: 200)
        ])

        // Decorative top bar
        decorativeBar.backgroundColor = ChromaticPalette.ceruleanGlow
        decorativeBar.translatesAutoresizingMaskIntoConstraints = false
        cardPanel.addSubview(decorativeBar)

        NSLayoutConstraint.activate([
            decorativeBar.topAnchor.constraint(equalTo: cardPanel.topAnchor),
            decorativeBar.leadingAnchor.constraint(equalTo: cardPanel.leadingAnchor),
            decorativeBar.trailingAnchor.constraint(equalTo: cardPanel.trailingAnchor),
            decorativeBar.heightAnchor.constraint(equalToConstant: 4)
        ])

        // Title
        titleInscription.font = UIFont(name: "AvenirNext-Bold", size: 22)
        titleInscription.textColor = ChromaticPalette.ivoryScript
        titleInscription.textAlignment = .center
        titleInscription.numberOfLines = 0
        titleInscription.translatesAutoresizingMaskIntoConstraints = false
        cardPanel.addSubview(titleInscription)

        NSLayoutConstraint.activate([
            titleInscription.topAnchor.constraint(equalTo: decorativeBar.bottomAnchor, constant: 24),
            titleInscription.leadingAnchor.constraint(equalTo: cardPanel.leadingAnchor, constant: 20),
            titleInscription.trailingAnchor.constraint(equalTo: cardPanel.trailingAnchor, constant: -20)
        ])

        // Message
        messageInscription.font = UIFont(name: "AvenirNext-Regular", size: 15)
        messageInscription.textColor = ChromaticPalette.silverMist
        messageInscription.textAlignment = .center
        messageInscription.numberOfLines = 0
        messageInscription.translatesAutoresizingMaskIntoConstraints = false
        cardPanel.addSubview(messageInscription)

        NSLayoutConstraint.activate([
            messageInscription.topAnchor.constraint(equalTo: titleInscription.bottomAnchor, constant: 12),
            messageInscription.leadingAnchor.constraint(equalTo: cardPanel.leadingAnchor, constant: 20),
            messageInscription.trailingAnchor.constraint(equalTo: cardPanel.trailingAnchor, constant: -20)
        ])

        // Action buttons stack
        actionStack.axis = .vertical
        actionStack.spacing = 10
        actionStack.distribution = .fillEqually
        actionStack.translatesAutoresizingMaskIntoConstraints = false
        cardPanel.addSubview(actionStack)

        NSLayoutConstraint.activate([
            actionStack.topAnchor.constraint(equalTo: messageInscription.bottomAnchor, constant: 24),
            actionStack.leadingAnchor.constraint(equalTo: cardPanel.leadingAnchor, constant: 24),
            actionStack.trailingAnchor.constraint(equalTo: cardPanel.trailingAnchor, constant: -24),
            actionStack.bottomAnchor.constraint(equalTo: cardPanel.bottomAnchor, constant: -24),
            actionStack.heightAnchor.constraint(greaterThanOrEqualToConstant: 48)
        ])
    }

    // MARK: - Configuration

    func configure(title: String, message: String, actions: [(String, UIColor, () -> Void)]) {
        titleInscription.text = title
        messageInscription.text = message

        actionStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        actionHandlers.removeAll()

        for (index, action) in actions.enumerated() {
            let btn = fabricateActionButton(title: action.0, color: action.1, tag: index)
            actionStack.addArrangedSubview(btn)
            actionHandlers.append(action.2)
        }
    }

    private func fabricateActionButton(title: String, color: UIColor, tag: Int) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = UIFont(name: "AvenirNext-DemiBold", size: 16)
        btn.backgroundColor = color
        btn.layer.cornerRadius = 12
        btn.tag = tag
        btn.heightAnchor.constraint(equalToConstant: 48).isActive = true
        btn.addTarget(self, action: #selector(actionButtonPressed(_:)), for: .touchUpInside)

        // Hover effect
        btn.addTarget(self, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        btn.addTarget(self, action: #selector(buttonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])

        return btn
    }

    @objc private func actionButtonPressed(_ sender: UIButton) {
        let idx = sender.tag
        dismissBanner {
            if idx < self.actionHandlers.count {
                self.actionHandlers[idx]()
            }
        }
    }

    @objc private func buttonTouchDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            sender.alpha = 0.85
        }
    }

    @objc private func buttonTouchUp(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = .identity
            sender.alpha = 1.0
        }
    }

    // MARK: - Present / Dismiss

    func presentBanner(on parentView: UIView) {
        frame = parentView.bounds
        parentView.addSubview(self)

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8,
                       initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.curtainView.alpha = 1.0
            self.cardPanel.alpha = 1.0
            self.cardPanel.transform = .identity
        }
    }

    func dismissBanner(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.2, animations: {
            self.curtainView.alpha = 0
            self.cardPanel.alpha = 0
            self.cardPanel.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        }) { _ in
            self.removeFromSuperview()
            completion?()
        }
    }
}
