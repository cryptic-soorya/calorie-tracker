import Foundation

/// Indian household measures → grams (PRD F5).
/// The weights are typical cooked-food estimates, meant to be tuned against a kitchen scale.
enum PortionUnits {
    enum Unit: String, CaseIterable, Codable, Sendable {
        case gram, katori, bowl, ladle, chapati, piece, plate, cup, tablespoon, teaspoon, glass

        /// Weight of one unit when the food has no override of its own.
        var defaultGrams: Double {
            switch self {
            case .gram: 1
            case .katori: 150
            case .bowl: 250
            case .ladle: 60
            case .chapati: 40
            case .piece: 50
            case .plate: 300
            case .cup: 200
            case .tablespoon: 15
            case .teaspoon: 5
            case .glass: 250
            }
        }

        var label: String {
            switch self {
            case .gram: "g"
            case .tablespoon: "tbsp"
            case .teaspoon: "tsp"
            case .chapati: "roti / chapati"
            default: rawValue
            }
        }
    }

    private struct Override {
        var names: [String]
        var grams: [Unit: Double]
    }

    private static let overrides: [Override] = [
        Override(names: ["rice", "choru"], grams: [.katori: 130, .cup: 160, .plate: 250, .ladle: 80]),
        Override(names: ["biryani", "biriyani"], grams: [.plate: 350, .cup: 180]),
        Override(names: ["thoran", "mezhukkupuratti", "poriyal"], grams: [.katori: 100, .ladle: 40]),
        Override(names: ["puttu"], grams: [.piece: 100]),
        Override(names: ["appam"], grams: [.piece: 60]),
        Override(names: ["idiyappam"], grams: [.piece: 40]),
        Override(names: ["idli", "idly"], grams: [.piece: 40]),
        Override(names: ["dosa", "dosha"], grams: [.piece: 80]),
        Override(names: ["puri", "poori"], grams: [.piece: 25]),
        Override(names: ["parotta", "porotta", "paratha"], grams: [.piece: 80, .chapati: 80]),
        Override(names: ["vada", "vade"], grams: [.piece: 45]),
        Override(names: ["egg"], grams: [.piece: 50]),
        Override(names: ["banana", "pazham"], grams: [.piece: 100]),
        Override(names: ["ghee", "oil"], grams: [.tablespoon: 14, .teaspoon: 5]),
    ]

    /// Grams in one `unit` of `food`.
    static func gramsPerUnit(_ unit: Unit, food: String = "") -> Double {
        guard unit != .gram else { return 1 }
        let dish = lastWord(of: food)
        let match = overrides.first { $0.names.contains { dish == $0 || dish == $0 + "s" } }
        return match?.grams[unit] ?? unit.defaultGrams
    }

    /// Total weight of `quantity` units. Negative or non-finite quantities give 0.
    static func grams(_ quantity: Double, _ unit: Unit, food: String = "") -> Double {
        guard quantity.isFinite, quantity > 0 else { return 0 }
        return quantity * gramsPerUnit(unit, food: food)
    }

    /// The dish type is usually the last word: "Masala dosa" is a dosa, "Dosa chutney" is not.
    /// Text in brackets, such as a local name, is ignored.
    private static func lastWord(of food: String) -> String {
        let name = food.lowercased().prefix { $0 != "(" }
        return name.split { !$0.isLetter }.last.map(String.init) ?? ""
    }
}
