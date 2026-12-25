import Testing
@testable import Surplus

struct PortionUnitsTests {
    @Test(arguments: [(PortionUnits.Unit.katori, 150.0), (.ladle, 60), (.chapati, 40), (.gram, 1)])
    func defaults(unit: PortionUnits.Unit, grams: Double) {
        #expect(PortionUnits.gramsPerUnit(unit) == grams)
    }

    @Test func quantityMultiplies() {
        #expect(PortionUnits.grams(3, .chapati) == 120)
        #expect(PortionUnits.grams(1.5, .katori, food: "Sambar") == 225)
    }

    @Test func foodOverridesBeatDefaults() {
        #expect(PortionUnits.gramsPerUnit(.katori, food: "Cabbage thoran") == 100)
        #expect(PortionUnits.gramsPerUnit(.piece, food: "Masala Dosa") == 80)
        #expect(PortionUnits.gramsPerUnit(.piece, food: "boiled eggs") == 50)
        #expect(PortionUnits.gramsPerUnit(.piece, food: "Puttu (പുട്ട്)") == 100)
    }

    @Test func matchesOnlyTheDishWord() {
        #expect(PortionUnits.gramsPerUnit(.piece, food: "Dosa chutney") == 50)
        #expect(PortionUnits.gramsPerUnit(.katori, food: "Licorice") == 150)
    }

    @Test func unitWithoutOverrideFallsBack() {
        #expect(PortionUnits.gramsPerUnit(.ladle, food: "Dosa") == 60)
        #expect(PortionUnits.gramsPerUnit(.gram, food: "Rice") == 1)
    }

    @Test(arguments: [0.0, -2, .infinity, .nan])
    func badQuantityIsZero(quantity: Double) {
        #expect(PortionUnits.grams(quantity, .katori) == 0)
    }
}
