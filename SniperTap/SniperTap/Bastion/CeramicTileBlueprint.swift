//
//  CeramicTileBlueprint.swift
//  SniperTap
//

import Foundation

/// Represents the suit / family of a mahjong tile
enum PorcelainSuit: String, CaseIterable {
    case tong = "tong"  // Circles
    case wan  = "wan"   // Characters
    case tiao = "tiao"  // Bamboo
}

/// Represents special tiles (honor tiles)
enum HonorInsignia: String, CaseIterable {
    case green = "green"
    case red   = "red"
    case white = "white"
}

/// Represents wind tiles
enum GaleDirection: String, CaseIterable {
    case east  = "east"
    case south = "south"
    case west  = "west"
    case north = "north"
}

/// The core tile model representing a single mahjong tile in the game
struct CeramicTileBlueprint: Equatable, Hashable {

    enum TileKind: Equatable, Hashable {
        case suited(PorcelainSuit, Int)   // suit + number (1~9)
        case honor(HonorInsignia)
        case wind(GaleDirection)
    }

    let kind: TileKind
    let uniqueTag: String  // UUID for identifying this specific tile instance

    init(kind: TileKind) {
        self.kind = kind
        self.uniqueTag = UUID().uuidString
    }

    /// Returns the asset name in the project
    var artworkIdentifier: String {
        switch kind {
        case .suited(let suit, let number):
            return "st_tile_\(suit.rawValue)_\(number)"
        case .honor(let insignia):
            return "st_tile_\(insignia.rawValue)"
        case .wind(let direction):
            return "st_tile_\(direction.rawValue)"
        }
    }

    /// Display label for the tile
    var inscriptionLabel: String {
        switch kind {
        case .suited(let suit, let number):
            let suitName: String
            switch suit {
            case .tong: suitName = "Dot"
            case .wan:  suitName = "Char"
            case .tiao: suitName = "Bamboo"
            }
            return "\(number) \(suitName)"
        case .honor(let insignia):
            return insignia.rawValue.capitalized
        case .wind(let direction):
            return direction.rawValue.capitalized
        }
    }

    /// The numeric value (only for suited tiles)
    var faceValue: Int? {
        if case .suited(_, let n) = kind { return n }
        return nil
    }

    /// The suit (only for suited tiles)
    var suitCategory: PorcelainSuit? {
        if case .suited(let s, _) = kind { return s }
        return nil
    }

    /// Whether this is a bomb tile (special: honor tiles act as bombs in certain modes)
    var isVolatilePayload: Bool {
        if case .honor = kind { return true }
        return false
    }

    // MARK: - Equatable / Hashable
    static func == (lhs: CeramicTileBlueprint, rhs: CeramicTileBlueprint) -> Bool {
        lhs.uniqueTag == rhs.uniqueTag
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(uniqueTag)
    }

    // MARK: - Kind matching (ignoring instance uniqueTag)
    func matchesKind(_ other: CeramicTileBlueprint) -> Bool {
        switch (kind, other.kind) {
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

// MARK: - Tile Factory
struct CeramicKiln {

    /// Generate all available suited tiles (1~9 for each suit)
    static func forgeSuitedCollection() -> [CeramicTileBlueprint] {
        var collection: [CeramicTileBlueprint] = []
        for suit in PorcelainSuit.allCases {
            for num in 1...9 {
                collection.append(CeramicTileBlueprint(kind: .suited(suit, num)))
            }
        }
        return collection
    }

    /// Generate a random batch of tiles for a wave
    static func assembleWaveBatch(quantity: Int, includeBombs: Bool = false) -> [CeramicTileBlueprint] {
        var pool: [CeramicTileBlueprint.TileKind] = []

        // Add suited tiles
        for suit in PorcelainSuit.allCases {
            for num in 1...9 {
                pool.append(.suited(suit, num))
            }
        }

        // Add wind tiles
        for wind in GaleDirection.allCases {
            pool.append(.wind(wind))
        }

        var batch: [CeramicTileBlueprint] = []
        for _ in 0..<quantity {
            if let randomKind = pool.randomElement() {
                batch.append(CeramicTileBlueprint(kind: randomKind))
            }
        }

        // Optionally inject a bomb tile
        if includeBombs && Int.random(in: 0...2) == 0 {
            let bombInsignia = HonorInsignia.allCases.randomElement()!
            let bombTile = CeramicTileBlueprint(kind: .honor(bombInsignia))
            let insertIndex = Int.random(in: 0...min(batch.count, batch.count))
            batch.insert(bombTile, at: insertIndex)
        }

        return batch
    }
}
