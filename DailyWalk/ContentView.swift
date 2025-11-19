//
//  ContentView.swift
//  DailyWalk
//
//  Created by Naveennaidu Mummana on 19/11/25.
//

import SwiftUI
import HealthKit
import Observation

struct ContentView: View {
    @Environment(HealthDataManager.self) private var healthManager
    @AppStorage("hasConnectedHealthKit") private var hasConnectedHealthKit = false
    @State private var isRequestingAccess = false

    var body: some View {
        ZStack {
            if hasConnectedHealthKit {
                HomeScreen()
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            } else {
                OnboardingScreen(isRequestingAccess: isRequestingAccess) {
                    requestHealthAccess()
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .task(id: hasConnectedHealthKit) {
            if hasConnectedHealthKit {
                healthManager.refreshIfNeeded()
            }
        }
        .animation(.easeInOut(duration: 0.35), value: hasConnectedHealthKit)
    }

    private func requestHealthAccess() {
        guard !isRequestingAccess else { return }
        isRequestingAccess = true

        healthManager.requestAuthorization { success in
            DispatchQueue.main.async {
                isRequestingAccess = false
                if success {
                    hasConnectedHealthKit = true
                }
            }
        }
    }
}

// MARK: - Onboarding

private struct OnboardingScreen: View {
    var isRequestingAccess: Bool
    var connectAction: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.13, green: 0.17, blue: 0.36), Color(red: 0.04, green: 0.43, blue: 0.47)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Text("DailyWalk")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text("Connect to Apple Health to see a beautiful map of your walking habits all month long.")
                    .multilineTextAlignment(.center)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 32)

                Spacer()

                Button(action: connectAction) {
                    HStack {
                        Image(systemName: isRequestingAccess ? "hourglass" : "heart.fill")
                            .symbolEffect(.pulse, value: isRequestingAccess)
                        Text(isRequestingAccess ? "Requesting Access" : "Connect My Health Kit Health Data")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .foregroundStyle(Color(red: 0.04, green: 0.43, blue: 0.47))
                }
                .disabled(isRequestingAccess)
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }
}

// MARK: - Home Screen

private struct HomeScreen: View {
    @Environment(HealthDataManager.self) private var healthManager
    @State private var now = Date()

    private var totalSteps: Int {
        healthManager.dailySteps.reduce(0) { $0 + $1.steps }
    }

    private var bestDay: HealthDataManager.DaySteps? {
        healthManager.dailySteps.max(by: { $0.steps < $1.steps })
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    summary
                    contributionSection
                }
                .padding(.horizontal, 24)
                .padding(.top, 32)
                .padding(.bottom, 48)
            }
        }
        .onAppear { now = Date() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("DailyWalk")
                .font(.system(size: 36, weight: .bold, design: .rounded))
            Text(now.formatted(.dateTime.month(.wide).year()))
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var summary: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                SummaryCard(title: "Month Steps", value: totalSteps.formatted())

                SummaryCard(
                    title: "Best Day",
                    value: bestDay?.steps.formatted() ?? "0",
                    detail: bestDay.map { DateFormatter.dayFormatter.string(from: $0.date) } ?? "—"
                )
            }

            if let message = healthManager.lastError {
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        }
    }

    @ViewBuilder
    private var contributionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("This Month")
                    .font(.headline)
                Spacer()
                Button(action: healthManager.fetchMonthlySteps) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                        .labelStyle(.iconOnly)
                }
                .disabled(healthManager.isLoading)
            }

            if healthManager.isLoading {
                ProgressView("Loading your walks…")
                    .frame(maxWidth: .infinity)
            } else if healthManager.dailySteps.isEmpty {
                Text("Once HealthKit syncs, your walks for the month will appear here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ContributionGrid(days: healthManager.dailySteps)
                ContributionLegend()
            }
        }
    }
}

private struct SummaryCard: View {
    var title: String
    var value: String
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title.weight(.bold))
            if let detail = detail {
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }
}

// MARK: - Contribution Grid

private struct ContributionGrid: View {
    var days: [HealthDataManager.DaySteps]
    private let columns = Array(repeating: GridItem(.flexible(minimum: 20, maximum: 32), spacing: 6), count: 7)
    private let calendar = Calendar.current

    var body: some View {
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(paddedDays.enumerated()), id: \.offset) { entry in
                if let day = entry.element {
                    ContributionCell(day: day)
                } else {
                    Color.clear.frame(height: 24)
                }
            }
        }
    }

    private var paddedDays: [HealthDataManager.DaySteps?] {
        let sortedDays = days.sorted(by: { $0.date < $1.date })
        guard let firstDay = sortedDays.first else { return [] }
        let weekday = calendar.component(.weekday, from: firstDay.date)
        let offset = (weekday + 5) % 7 // convert to Monday-first grid
        return Array(repeating: nil, count: offset) + sortedDays.map { Optional($0) }
    }
}

private struct ContributionCell: View {
    var day: HealthDataManager.DaySteps
    private let calendar = Calendar.current

    var body: some View {
        let steps = day.steps
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(color(for: steps))
            .frame(width: 28, height: 28)
            .overlay(
                Text("\(calendar.component(.day, from: day.date))")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(steps == 0 ? 0.4 : 0.9))
            )
            .accessibilityLabel("\(steps) steps on \(DateFormatter.accessibilityFormatter.string(from: day.date))")
    }

    private func color(for steps: Int) -> Color {
        guard steps > 0 else { return Color.gray.opacity(0.25) }
        let normalized = min(Double(steps) / 12000.0, 1.0)
        let brightness = 0.35 + (1 - normalized) * 0.4
        let saturation = 0.45 + normalized * 0.4
        return Color(hue: 0.33, saturation: saturation, brightness: brightness)
    }
}

private struct ContributionLegend: View {
    var body: some View {
        HStack(spacing: 8) {
            Text("Less")
                .font(.caption)
                .foregroundStyle(.secondary)

            ForEach([0, 2000, 5000, 8000, 12000], id: \.self, content: legendCell)

            Text("More")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func legendCell(_ steps: Int) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(color(for: steps))
            .frame(width: 18, height: 18)
    }

    private func color(for steps: Int) -> Color {
        guard steps > 0 else { return Color.gray.opacity(0.25) }
        let normalized = min(Double(steps) / 12000.0, 1.0)
        let brightness = 0.35 + (1 - normalized) * 0.4
        let saturation = 0.45 + normalized * 0.4
        return Color(hue: 0.33, saturation: saturation, brightness: brightness)
    }
}

// MARK: - Health Data Manager

@MainActor
@Observable final class HealthDataManager {
    struct DaySteps: Identifiable {
        let date: Date
        let steps: Int

        var id: Date { date }
    }

    private(set) var dailySteps: [DaySteps] = []
    var isLoading = false
    var lastError: String?

    private let healthStore = HKHealthStore()
    private let calendar = Calendar.current

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        guard HKHealthStore.isHealthDataAvailable(),
              let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            DispatchQueue.main.async {
                self.lastError = "Health data is not available on this device."
            }
            completion(false)
            return
        }

        healthStore.requestAuthorization(toShare: [], read: [stepType]) { success, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.lastError = error.localizedDescription
                }
                if success {
                    self.fetchMonthlySteps()
                }
                completion(success)
            }
        }
    }

    func refreshIfNeeded() {
        guard dailySteps.isEmpty else { return }
        fetchMonthlySteps()
    }

    func fetchMonthlySteps() {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }

        isLoading = true
        lastError = nil

        let now = Date()
        guard let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) else {
            isLoading = false
            return
        }

        var interval = DateComponents()
        interval.day = 1

        let predicate = HKQuery.predicateForSamples(withStart: startOfMonth, end: now, options: .strictStartDate)
        let query = HKStatisticsCollectionQuery(
            quantityType: stepType,
            quantitySamplePredicate: predicate,
            options: .cumulativeSum,
            anchorDate: calendar.startOfDay(for: startOfMonth),
            intervalComponents: interval
        )

        query.initialResultsHandler = { [weak self] _, collection, error in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.isLoading = false

                if let error = error {
                    self.lastError = error.localizedDescription
                    self.dailySteps = []
                    return
                }

                guard let collection = collection else {
                    self.dailySteps = []
                    return
                }

                var days: [DaySteps] = []
                collection.enumerateStatistics(from: startOfMonth, to: now) { statistics, _ in
                    let steps = Int(statistics.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0)
                    days.append(DaySteps(date: statistics.startDate, steps: steps))
                }

                self.dailySteps = days.sorted(by: { $0.date < $1.date })
            }
        }

        healthStore.execute(query)
    }
}

private extension DateFormatter {
    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter
    }()

    static let accessibilityFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter
    }()
}

#Preview {
    ContentView()
        .environment(HealthDataManager())
}
