import Foundation
import HealthKit

@MainActor
class StepManager: ObservableObject {
    @Published var steps: Int = 0
    @Published var errorMessage: String?

    let goal = 10_000

    private let healthStore = HKHealthStore()
    private let stepType = HKQuantityType(.stepCount)

    func requestAccessAndFetch() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            errorMessage = "Health data is not available on this device."
            return
        }

        do {
            try await healthStore.requestAuthorization(toShare: [], read: [stepType])
            await fetchTodaySteps()
        } catch {
            errorMessage = "Could not access Health data."
        }
    }

    func fetchTodaySteps() async {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: .now, options: .strictStartDate)

        let descriptor = HKStatisticsQueryDescriptor(
            predicate: HKSamplePredicate.quantitySample(type: stepType, predicate: predicate),
            options: .cumulativeSum
        )

        do {
            let result = try await descriptor.result(for: healthStore)
            let sum = result?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
            steps = Int(sum)
            errorMessage = nil
        } catch {
            errorMessage = "Failed to fetch step data."
        }
    }
}
