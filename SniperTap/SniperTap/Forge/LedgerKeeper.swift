//
//  LedgerKeeper.swift
//  SniperTap
//
//  Manages score tracking and persistent high score storage

import Foundation

/// Handles scoring logic and persistence
final class LedgerKeeper {

    private let highScoreKey = "st_pinnacle_record"
    private let totalGamesKey = "st_expedition_count"

    private(set) var runningTally: Int = 0
    private(set) var correctTaps: Int = 0
    private(set) var incorrectTaps: Int = 0

    // Score constants
    private let correctReward = 10
    private let incorrectPenalty = -5

    /// Register a correct tap with current multiplier
    func creditCorrectTap(multiplier: Int) -> Int {
        let earned = correctReward * multiplier
        runningTally += earned
        correctTaps += 1
        return earned
    }

    /// Register an incorrect tap
    func debitIncorrectTap() -> Int {
        runningTally = max(0, runningTally + incorrectPenalty)
        incorrectTaps += 1
        return incorrectPenalty
    }

    /// Finalize score and update persistent records
    func sealLedger() {
        let previousPinnacle = fetchPinnacleRecord()
        if runningTally > previousPinnacle {
            UserDefaults.standard.set(runningTally, forKey: highScoreKey)
        }
        let totalGames = UserDefaults.standard.integer(forKey: totalGamesKey)
        UserDefaults.standard.set(totalGames + 1, forKey: totalGamesKey)
    }

    /// Retrieve the all-time high score
    func fetchPinnacleRecord() -> Int {
        UserDefaults.standard.integer(forKey: highScoreKey)
    }

    /// Total games played
    func fetchExpeditionCount() -> Int {
        UserDefaults.standard.integer(forKey: totalGamesKey)
    }

    /// Accuracy percentage
    var precisionRatio: Double {
        let total = correctTaps + incorrectTaps
        guard total > 0 else { return 0 }
        return Double(correctTaps) / Double(total) * 100.0
    }

    /// Reset for a new game
    func purgeLedger() {
        runningTally = 0
        correctTaps = 0
        incorrectTaps = 0
    }
}
