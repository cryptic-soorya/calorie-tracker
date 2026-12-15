import Foundation
import SwiftData

@Model
final class UserProfile {
    enum Sex: String, Codable, CaseIterable { case male, female, other }
    enum ActivityLevel: String, Codable, CaseIterable { case sedentary, light, moderate, active, veryActive }
    enum GoalMode: String, Codable, CaseIterable { case gain, maintain, lose }

    var heightCm: Double
    var sex: Sex
    var birthYear: Int
    var activityLevel: ActivityLevel
    var goalMode: GoalMode
    /// Target change in body weight per week, in kg (positive for gain, negative for lose).
    var weeklyPaceKg: Double

    init(
        heightCm: Double = 175,
        sex: Sex = .male,
        birthYear: Int = 2003,
        activityLevel: ActivityLevel = .moderate,
        goalMode: GoalMode = .gain,
        weeklyPaceKg: Double = 0.25
    ) {
        self.heightCm = heightCm
        self.sex = sex
        self.birthYear = birthYear
        self.activityLevel = activityLevel
        self.goalMode = goalMode
        self.weeklyPaceKg = weeklyPaceKg
    }
}
