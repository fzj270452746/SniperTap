//
//  SkirmishDifficulty.swift
//  SniperTap
//
//  Defines game mode options

import Foundation

/// Available game modes
enum SkirmishDifficulty: Int, CaseIterable {
    case blitz = 0      // Fast mode - tiles disappear quickly
    case cerebral = 1   // Brain mode - complex rules
    case havoc = 2      // Chaos mode - multiple rules

    var displayTitle: String {
        switch self {
        case .blitz:    return "Blitz"
        case .cerebral: return "Cerebral"
        case .havoc:    return "Havoc"
        }
    }

    var taglineText: String {
        switch self {
        case .blitz:    return "Lightning speed!"
        case .cerebral: return "Think fast!"
        case .havoc:    return "Pure chaos!"
        }
    }

    var roundDuration: TimeInterval {
        switch self {
        case .blitz:    return 45
        case .cerebral: return 75
        case .havoc:    return 60
        }
    }

    var tileSpeedFactor: Double {
        switch self {
        case .blitz:    return 0.85   // Slightly faster
        case .cerebral: return 1.3    // More time to think
        case .havoc:    return 1.0
        }
    }
}
