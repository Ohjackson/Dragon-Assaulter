import Foundation

struct PlayerProgress: Codable {
    var unlockedStage: Int
    var gold: Int
    var upgrades: Upgrades

    struct Upgrades: Codable {
        var damageLevel: Int
        var volleyLevel: Int
        var reloadLevel: Int
    }
}

extension PlayerProgress {
    private static let storageKey = "PlayerProgress.v1"

    static func load() -> PlayerProgress {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(PlayerProgress.self, from: data) {
            return decoded
        }
        return PlayerProgress(unlockedStage: 1,
                              gold: 0,
                              upgrades: .init(damageLevel: 1, volleyLevel: 0, reloadLevel: 1))
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: PlayerProgress.storageKey)
        }
    }

    // MARK: - Derived values
    var damageValue: CGFloat {
        let base: CGFloat = 10
        let perLevel: CGFloat = 3
        return base + perLevel * CGFloat(max(0, upgrades.damageLevel - 1))
    }

    var volleyAngles: [CGFloat] {
        switch upgrades.volleyLevel {
        case 0: return [0]
        case 1: return [-5, 5]
        case 2: return [-7, 0, 7]
        case 3: return [-10, -3, 3, 10]
        case 4: return [-12, -6, 0, 6, 12]
        default: return [-14, -8, -3, 3, 8, 14]
        }
    }

    var reloadCooldown: TimeInterval {
        let base: TimeInterval = 1.20
        let multiplier: Double
        switch upgrades.reloadLevel {
        case 1: multiplier = 1.0
        case 2: multiplier = 0.90
        case 3: multiplier = 0.80
        case 4: multiplier = 0.72
        default: multiplier = 0.65
        }
        return base * multiplier
    }
}
