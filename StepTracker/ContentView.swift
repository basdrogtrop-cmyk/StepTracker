import SwiftUI

struct ContentView: View {
    @StateObject private var stepManager = StepManager()

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Text("Today's Steps")
                .font(.title2)
                .foregroundStyle(.secondary)

            Text(stepManager.steps.formatted())
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .contentTransition(.numericText())

            ProgressView(value: min(Double(stepManager.steps) / Double(stepManager.goal), 1.0))
                .tint(stepManager.steps >= stepManager.goal ? .green : .blue)
                .scaleEffect(y: 2)
                .padding(.horizontal, 40)

            Text("Goal: \(stepManager.goal.formatted())")
                .foregroundStyle(.secondary)

            Spacer()

            if let error = stepManager.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .padding()
        .task {
            await stepManager.requestAccessAndFetch()
        }
        .refreshable {
            await stepManager.fetchTodaySteps()
        }
    }
}

#Preview {
    ContentView()
}
