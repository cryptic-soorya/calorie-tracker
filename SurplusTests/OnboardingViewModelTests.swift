import Foundation
import SwiftData
import Testing
@testable import Surplus

@MainActor
struct OnboardingViewModelTests {
    @Test func reachingTargetsStepCalculatesTargets() {
        let vm = OnboardingViewModel()
        vm.next(); vm.next()
        #expect(vm.step == .targets)
        #expect(vm.kcal == GoalCalculator.targets(for: vm.calculatorInput).kcal)
        #expect(vm.kcal > 0)
    }

    @Test func backNeverGoesBelowFirstStep() {
        let vm = OnboardingViewModel()
        vm.back()
        #expect(vm.step == .body)
    }

    @Test func saveCreatesProfileGoalAndWeight() throws {
        let context = ModelContext(try SurplusSchema.makeContainer(inMemory: true))
        let vm = OnboardingViewModel()
        vm.age = 22
        vm.weightKg = 61.5
        vm.next(); vm.next()
        vm.kcal += 100 // user edit must be what gets saved

        let now = Date(timeIntervalSince1970: 1_800_000_000) // 2027
        try vm.save(in: context, now: now, calendar: Calendar(identifier: .gregorian))

        let profile = try #require(try context.fetch(FetchDescriptor<UserProfile>()).first)
        let goal = try #require(try context.fetch(FetchDescriptor<Goal>()).first)
        let weight = try #require(try context.fetch(FetchDescriptor<WeightEntry>()).first)
        #expect(profile.birthYear == 2027 - 22)
        #expect(profile.weeklyPaceKg == 0.25)
        #expect(goal.kcal == vm.kcal)
        #expect(weight.kg == 61.5)
    }

    @Test func paceSignFollowsGoalMode() throws {
        for (mode, expected) in [(UserProfile.GoalMode.lose, -0.5), (.maintain, 0), (.gain, 0.5)] {
            let context = ModelContext(try SurplusSchema.makeContainer(inMemory: true))
            let vm = OnboardingViewModel()
            vm.goalMode = mode
            vm.weeklyPaceKg = 0.5
            vm.next(); vm.next()
            try vm.save(in: context)
            let profile = try #require(try context.fetch(FetchDescriptor<UserProfile>()).first)
            #expect(profile.weeklyPaceKg == expected)
        }
    }
}
