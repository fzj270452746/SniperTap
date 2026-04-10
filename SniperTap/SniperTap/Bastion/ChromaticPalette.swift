//
//  ChromaticPalette.swift
//  SniperTap
//

import UIKit

/// Centralized color definitions for the entire game
struct ChromaticPalette {

    // MARK: - Primary Gradient
    static let azureCrest     = UIColor(red: 0.15, green: 0.25, blue: 0.55, alpha: 1.0)
    static let midnightVeil   = UIColor(red: 0.08, green: 0.10, blue: 0.32, alpha: 1.0)
    static let obsidianFloor  = UIColor(red: 0.04, green: 0.05, blue: 0.18, alpha: 1.0)

    // MARK: - Accent Colors
    static let goldenEmber    = UIColor(red: 1.0, green: 0.78, blue: 0.20, alpha: 1.0)
    static let crimsonFlare   = UIColor(red: 0.95, green: 0.22, blue: 0.25, alpha: 1.0)
    static let verdantPulse   = UIColor(red: 0.20, green: 0.85, blue: 0.45, alpha: 1.0)
    static let ceruleanGlow   = UIColor(red: 0.25, green: 0.70, blue: 1.0, alpha: 1.0)

    // MARK: - Text
    static let ivoryScript    = UIColor.white
    static let silverMist     = UIColor(white: 0.75, alpha: 1.0)
    static let dimmedWhisper  = UIColor(white: 0.5, alpha: 0.7)

    // MARK: - Tile Visuals
    static let tileBaseSheen  = UIColor(red: 0.95, green: 0.92, blue: 0.85, alpha: 1.0)
    static let tileShadow     = UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.35)

    // MARK: - Combo States
    static let comboNormal    = UIColor(red: 0.25, green: 0.70, blue: 1.0, alpha: 1.0)
    static let comboHeated    = UIColor(red: 1.0, green: 0.55, blue: 0.10, alpha: 1.0)
    static let comboFrenzy    = UIColor(red: 1.0, green: 0.20, blue: 0.30, alpha: 1.0)

    // MARK: - Button
    static let buttonPrimary  = UIColor(red: 0.22, green: 0.48, blue: 0.95, alpha: 1.0)
    static let buttonHover    = UIColor(red: 0.30, green: 0.58, blue: 1.0, alpha: 1.0)

    // MARK: - Overlay
    static let scrimCurtain   = UIColor(red: 0.0, green: 0.0, blue: 0.0, alpha: 0.65)
}
