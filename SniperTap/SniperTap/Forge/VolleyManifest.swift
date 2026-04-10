//
//  VolleyManifest.swift
//  SniperTap
//
//  Manages wave generation: tile count, timing, difficulty curve

import Foundation

/// Defines the parameters of each wave
struct WaveSpecification {
    let tileCount: Int
    let displayDuration: TimeInterval  // How long tiles stay visible
    let includeBombs: Bool
    let waveIndex: Int
}

/// Generates wave specifications with progressive difficulty
final class VolleyManifest {

    private var waveCounter: Int = 0

    // Base configuration
    private let baseTileCount = 6
    private let maxTileCount = 12
    private let baseDuration: TimeInterval = 4.0
    private let minimumDuration: TimeInterval = 2.0

    /// Generate the next wave specification
    func dispatchNextWave() -> WaveSpecification {
        waveCounter += 1

        let tileCount = calculateTileCount()
        let duration = calculateDuration()
        let useBombs = waveCounter >= 5

        return WaveSpecification(
            tileCount: tileCount,
            displayDuration: duration,
            includeBombs: useBombs,
            waveIndex: waveCounter
        )
    }

    private func calculateTileCount() -> Int {
        let increment = min(waveCounter / 2, maxTileCount - baseTileCount)
        return baseTileCount + increment
    }

    private func calculateDuration() -> TimeInterval {
        let reduction = Double(waveCounter) * 0.1
        return max(baseDuration - reduction, minimumDuration)
    }

    /// Current wave index
    var currentWaveOrdinal: Int { waveCounter }

    /// Reset for new game
    func purgeManifest() {
        waveCounter = 0
    }
}
