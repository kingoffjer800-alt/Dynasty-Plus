import Foundation

enum AppTab: Hashable {
    case home, maker, mods, social, guestLab, settings
}

enum BTD6Variant: String, CaseIterable, Codable, Identifiable {
    case standard = "Bloons TD 6"
    case plus = "Bloons TD 6+"
    case netflix = "Bloons TD 6 Netflix"

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .standard: return "BTD6"
        case .plus: return "BTD6+"
        case .netflix: return "BTD6 Netflix"
        }
    }

    var launchURLString: String {
        switch self {
        case .standard: return "btd6://"
        case .plus: return "btd6plus://"
        case .netflix: return "btd6netflix://"
        }
    }

    var iconName: String {
        switch self {
        case .standard: return "gamecontroller.fill"
        case .plus: return "star.circle.fill"
        case .netflix: return "play.rectangle.fill"
        }
    }
}

enum PluginScope: String, Codable, CaseIterable {
    case main = "Main"
    case guestLab = "Guest Lab"
}

struct TowerRenameRule: Identifiable, Codable, Hashable {
    let id: UUID
    var baseTowerID: String
    var customName: String
    var customModelAsset: String

    init(id: UUID = UUID(), baseTowerID: String, customName: String, customModelAsset: String = "") {
        self.id = id
        self.baseTowerID = baseTowerID
        self.customName = customName
        self.customModelAsset = customModelAsset
    }
}

struct CustomHeroDef: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var role: String
    var modelAsset: String
    var level3Ability: String
    var level10Ability: String
}

struct CustomBloonDef: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var baseLayer: String
    var speedMultiplier: Double
    var modelAsset: String
    var specialTrait: String
}

struct CustomPowerDef: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var cooldownSec: Int
    var effectSummary: String
    var modelAsset: String
}

struct MonkeyKnowledgeNode: Identifiable, Codable, Hashable {
    let id: UUID
    var tree: String
    var title: String
    var bonusSummary: String
    var unlocked: Bool
}

struct ModPackDraft: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var version: String
    var scope: PluginScope
    var targetVariant: BTD6Variant
    var sandboxXPWhileModded: Bool
    var towerRenames: [TowerRenameRule]
    var customHeroes: [CustomHeroDef]
    var customBloons: [CustomBloonDef]
    var customPowers: [CustomPowerDef]
    var monkeyKnowledge: [MonkeyKnowledgeNode]
    var isEnabled: Bool

    var summary: String {
        "\(towerRenames.count) renames · \(customHeroes.count) heroes · \(customBloons.count) bloons · \(customPowers.count) powers · \(monkeyKnowledge.count) MK"
    }
}

struct GuestLabState: Codable {
    var offlineOnly: Bool = true
    var noAccountSandbox: Bool = true
    var xpSimulationEnabled: Bool = true
    var simulatedSandboxXP: Int = 0
    var notes: String = "Offline no-account sandbox metadata only. Does not modify live Ninja Kiwi account XP."
}

struct AIMessage: Identifiable, Codable, Hashable {
    let id: UUID
    let sender: String // "You" or "Dynasty AI"
    let text: String
}
