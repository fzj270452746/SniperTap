//
//  CascadeAccumulator.swift
//  SniperTap
//
//  Manages combo chain, scoring multipliers, and frenzy mode

import Foundation

/// Tracks the combo chain and calculates multipliers
final class CascadeAccumulator {

    private(set) var currentChain: Int = 0
    private(set) var peakChain: Int = 0
    private(set) var isFrenzyActive: Bool = false

    // Thresholds
    private let doubleThreshold  = 5
    private let tripleThreshold  = 10
    private let frenzyThreshold  = 20

    /// Called when a correct tap is registered
    func registerHit() {
        currentChain += 1
        if currentChain > peakChain {
            peakChain = currentChain
        }
        if currentChain >= frenzyThreshold && !isFrenzyActive {
            isFrenzyActive = true
        }
    }

    /// Called when an incorrect tap or miss occurs
    func shatterChain() {
        currentChain = 0
        isFrenzyActive = false
    }

    /// Current multiplier based on combo chain
    var activeMultiplier: Int {
        if isFrenzyActive { return 5 }
        if currentChain >= tripleThreshold { return 3 }
        if currentChain >= doubleThreshold { return 2 }
        return 1
    }

    /// Visual intensity level (0.0 - 1.0) for UI effects
    var intensityFraction: CGFloat {
        let maxReference: CGFloat = CGFloat(frenzyThreshold)
        return min(CGFloat(currentChain) / maxReference, 1.0)
    }

    /// Reset for new game
    func purgeState() {
        currentChain = 0
        peakChain = 0
        isFrenzyActive = false
    }
}
