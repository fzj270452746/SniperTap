//
//  VerdictOracle.swift
//  SniperTap
//
//  Manages target rules - determines what tiles players should tap each round

import Foundation

/// The type of rule currently active
enum DecreeKind: CaseIterable {
    case designatedTile      // Tap a specific tile (e.g. "Tap all 5-Dot")
    case suitRestriction     // Tap only tiles of a specific suit
    case pairRecognition     // Tap all paired tiles
    case sequenceOrigin      // Tap the first tile of any consecutive sequence
    case exclusionMandate    // Do NOT tap a specific tile
    case windHarvest         // Tap all wind tiles
}

/// Represents the active rule for a wave
struct TargetDecree {
    let kind: DecreeKind
    let descriptionText: String

    // For designated tile rules
    var pinnedSuit: PorcelainSuit?
    var pinnedNumber: Int?
    // For wind harvest
    var pinnedWind: GaleDirection?

    /// Determine if a tile is a valid target under this decree
    func isTileTargeted(_ tile: CeramicTileBlueprint, allTilesInWave: [CeramicTileBlueprint]) -> Bool {
        switch kind {
        case .designatedTile:
            guard let suit = pinnedSuit, let number = pinnedNumber else { return false }
            return tile.suitCategory == suit && tile.faceValue == number

        case .suitRestriction:
            guard let suit = pinnedSuit else { return false }
            return tile.suitCategory == suit

        case .pairRecognition:
            // A tile is a target if there's another tile with the same kind
            let matchCount = allTilesInWave.filter { other in
                other.uniqueTag != tile.uniqueTag && areSameKind(tile, other)
            }.count
            return matchCount >= 1

        case .sequenceOrigin:
            // Check if this tile is the start of a consecutive run (e.g., 3 when 3,4,5 exist)
            guard let suit = tile.suitCategory, let val = tile.faceValue else { return false }
            let suitValues = allTilesInWave.compactMap { t -> Int? in
                guard t.suitCategory == suit else { return nil }
                return t.faceValue
            }
            let uniqueValues = Set(suitValues)
            return uniqueValues.contains(val + 1) && uniqueValues.contains(val + 2)

        case .exclusionMandate:
            // Target everything EXCEPT the pinned tile
            if let suit = pinnedSuit, let number = pinnedNumber {
                if tile.suitCategory == suit && tile.faceValue == number {
                    return false
                }
            }
            // Only suited tiles are targets in exclusion
            return tile.suitCategory != nil

        case .windHarvest:
            if case .wind = tile.kind { return true }
            return false
        }
    }

    private func areSameKind(_ a: CeramicTileBlueprint, _ b: CeramicTileBlueprint) -> Bool {
        switch (a.kind, b.kind) {
        case (.suited(let s1, let n1), .suited(let s2, let n2)):
            return s1 == s2 && n1 == n2
        case (.honor(let h1), .honor(let h2)):
            return h1 == h2
        case (.wind(let w1), .wind(let w2)):
            return w1 == w2
        default:
            return false
        }
    }
}

/// Generates decrees for each wave with increasing complexity
final class VerdictOracle {

    private var currentWaveIndex: Int = 0
    private var difficultyTier: Int { min(currentWaveIndex / 3, 4) }

    func advanceWave() {
        currentWaveIndex += 1
    }

    func resetOracle() {
        currentWaveIndex = 0
    }

    /// Generate a decree for the current wave
    func pronounceDecree(availableTiles: [CeramicTileBlueprint]) -> TargetDecree {
        let eligibleKinds: [DecreeKind]

        switch difficultyTier {
        case 0:
            eligibleKinds = [.designatedTile, .suitRestriction]
        case 1:
            eligibleKinds = [.designatedTile, .suitRestriction, .pairRecognition, .windHarvest]
        case 2:
            eligibleKinds = [.designatedTile, .suitRestriction, .pairRecognition, .sequenceOrigin, .windHarvest]
        default:
            eligibleKinds = DecreeKind.allCases
        }

        let selectedKind = eligibleKinds.randomElement() ?? .designatedTile
        return fabricateDecree(kind: selectedKind, tiles: availableTiles)
    }

    private func fabricateDecree(kind: DecreeKind, tiles: [CeramicTileBlueprint]) -> TargetDecree {
        switch kind {
        case .designatedTile:
            // Pick a suited tile that exists in the batch
            let suitedTiles = tiles.filter { $0.suitCategory != nil }
            if let chosen = suitedTiles.randomElement(),
               let suit = chosen.suitCategory,
               let num = chosen.faceValue {
                let suitLabel: String
                switch suit {
                case .tong: suitLabel = "Dot"
                case .wan:  suitLabel = "Char"
                case .tiao: suitLabel = "Bamboo"
                }
                return TargetDecree(
                    kind: .designatedTile,
                    descriptionText: "Tap all \(num)-\(suitLabel)",
                    pinnedSuit: suit,
                    pinnedNumber: num
                )
            }
            return TargetDecree(kind: .designatedTile, descriptionText: "Tap all 1-Dot",
                                pinnedSuit: .tong, pinnedNumber: 1)

        case .suitRestriction:
            let suit = PorcelainSuit.allCases.randomElement()!
            let suitLabel: String
            switch suit {
            case .tong: suitLabel = "Dot"
            case .wan:  suitLabel = "Char"
            case .tiao: suitLabel = "Bamboo"
            }
            return TargetDecree(
                kind: .suitRestriction,
                descriptionText: "Tap only \(suitLabel) tiles",
                pinnedSuit: suit
            )

        case .pairRecognition:
            return TargetDecree(
                kind: .pairRecognition,
                descriptionText: "Tap all paired tiles"
            )

        case .sequenceOrigin:
            return TargetDecree(
                kind: .sequenceOrigin,
                descriptionText: "Tap sequence starters"
            )

        case .exclusionMandate:
            let suitedTiles = tiles.filter { $0.suitCategory != nil }
            if let chosen = suitedTiles.randomElement(),
               let suit = chosen.suitCategory,
               let num = chosen.faceValue {
                let suitLabel: String
                switch suit {
                case .tong: suitLabel = "Dot"
                case .wan:  suitLabel = "Char"
                case .tiao: suitLabel = "Bamboo"
                }
                return TargetDecree(
                    kind: .exclusionMandate,
                    descriptionText: "DON'T tap \(num)-\(suitLabel)!",
                    pinnedSuit: suit,
                    pinnedNumber: num
                )
            }
            return TargetDecree(kind: .exclusionMandate, descriptionText: "DON'T tap 1-Dot!",
                                pinnedSuit: .tong, pinnedNumber: 1)

        case .windHarvest:
            return TargetDecree(
                kind: .windHarvest,
                descriptionText: "Tap all Wind tiles"
            )
        }
    }
}
