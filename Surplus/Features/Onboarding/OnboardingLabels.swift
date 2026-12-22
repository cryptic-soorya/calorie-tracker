import Foundation

/// Display text for the profile enums, kept out of the models so they stay pure data.
extension UserProfile.Sex {
    var label: String {
        switch self {
        case .male: "Male"
        case .female: "Female"
        case .other: "Other"
        }
    }
}

extension UserProfile.ActivityLevel {
    var label: String {
        switch self {
        case .sedentary: "Sedentary"
        case .light: "Lightly active"
        case .moderate: "Moderately active"
        case .active: "Very active"
        case .veryActive: "Athlete"
        }
    }

    var detail: String {
        switch self {
        case .sedentary: "Mostly sitting, little exercise"
        case .light: "Light exercise 1–3 days a week"
        case .moderate: "Training 3–5 days a week"
        case .active: "Hard training 6–7 days a week"
        case .veryActive: "Training twice a day or a physical job"
        }
    }
}

extension UserProfile.GoalMode {
    var label: String {
        switch self {
        case .gain: "Gain weight"
        case .maintain: "Maintain"
        case .lose: "Lose weight"
        }
    }

    var detail: String {
        switch self {
        case .gain: "Eat above maintenance to build weight and muscle"
        case .maintain: "Eat at maintenance"
        case .lose: "Eat below maintenance"
        }
    }
}
