//
//  HomeView.swift
//  DailyWalk
//
//  Created by Naveennaidu Mummana on 19/11/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var healthKitManager: HealthKitManager
    @State private var selectedDate: Date?
    @State private var showingSteps: Int?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                headerView
                contributionGridView
                statsView
                Spacer(minLength: 40)
            }
            .padding()
        }
        .background(Color(hex: "F5F5F5"))
        .onAppear {
            healthKitManager.fetchStepsForLast90Days()
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "figure.walk")
                    .font(.system(size: 32))
                    .foregroundColor(Color(hex: "4CAF50"))
                
                Text("DailyWalk")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "2E7D32"))
            }
            
            Text(formattedDateRange)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(.top, 20)
    }
    
    private var contributionGridView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Walking Activity")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "2E7D32"))
            
            ContributionGrid(
                dailySteps: healthKitManager.dailySteps,
                selectedDate: $selectedDate,
                showingSteps: $showingSteps
            )
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 4)
            
            if let date = selectedDate, let steps = showingSteps {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(formatDate(date))
                            .font(.system(size: 16, weight: .semibold))
                        Text("\(steps) steps")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color(hex: "4CAF50"))
                    }
                    Spacer()
                    Image(systemName: "figure.walk.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(colorForSteps(steps).opacity(0.8))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
                .transition(.scale.combined(with: .opacity))
            }
        }
    }
    
    private var statsView: some View {
        VStack(spacing: 16) {
            Text("Statistics")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hex: "2E7D32"))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                StatCard(
                    icon: "flame.fill",
                    title: "Total Steps",
                    value: "\(totalSteps)",
                    color: Color(hex: "FF6B6B")
                )
                
                StatCard(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Daily Avg",
                    value: "\(averageSteps)",
                    color: Color(hex: "4ECDC4")
                )
            }
            
            HStack(spacing: 12) {
                StatCard(
                    icon: "star.fill",
                    title: "Best Day",
                    value: "\(maxSteps)",
                    color: Color(hex: "FFD93D")
                )
                
                StatCard(
                    icon: "calendar.badge.checkmark",
                    title: "Active Days",
                    value: "\(activeDays)",
                    color: Color(hex: "A78BFA")
                )
            }
        }
    }
    
    private var totalSteps: Int {
        healthKitManager.dailySteps.values.reduce(0, +)
    }
    
    private var averageSteps: Int {
        guard !healthKitManager.dailySteps.isEmpty else { return 0 }
        return totalSteps / healthKitManager.dailySteps.count
    }
    
    private var maxSteps: Int {
        healthKitManager.dailySteps.values.max() ?? 0
    }
    
    private var activeDays: Int {
        healthKitManager.dailySteps.filter { $0.value > 0 }.count
    }
    
    private var formattedDateRange: String {
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .day, value: -89, to: endDate)!
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d, yyyy"
        return formatter.string(from: date)
    }
    
    private func colorForSteps(_ steps: Int) -> Color {
        switch steps {
        case 0:
            return Color(hex: "E0E0E0")
        case 1..<2500:
            return Color(hex: "C8E6C9")
        case 2500..<5000:
            return Color(hex: "81C784")
        case 5000..<7500:
            return Color(hex: "4CAF50")
        case 7500..<10000:
            return Color(hex: "388E3C")
        default:
            return Color(hex: "2E7D32")
        }
    }
}

struct ContributionGrid: View {
    let dailySteps: [Date: Int]
    @Binding var selectedDate: Date?
    @Binding var showingSteps: Int?
    
    private let columns = 7
    private let spacing: CGFloat = 4
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 4)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns), spacing: spacing) {
                ForEach(getLast90Days(), id: \.self) { date in
                    let steps = dailySteps[Calendar.current.startOfDay(for: date)] ?? 0
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(colorForSteps(steps))
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(selectedDate == date ? Color(hex: "2E7D32") : Color.clear, lineWidth: 2)
                        )
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedDate = date
                                showingSteps = steps
                            }
                        }
                }
            }
            
            HStack(spacing: 8) {
                Text("Less")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                
                ForEach([0, 2500, 5000, 7500, 10000], id: \.self) { steps in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colorForSteps(steps))
                        .frame(width: 12, height: 12)
                }
                
                Text("More")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(.top, 8)
        }
    }
    
    private func getLast90Days() -> [Date] {
        let calendar = Calendar.current
        let today = Date()
        return (0..<90).reversed().compactMap { daysAgo in
            calendar.date(byAdding: .day, value: -daysAgo, to: today)
        }
    }
    
    private func colorForSteps(_ steps: Int) -> Color {
        switch steps {
        case 0:
            return Color(hex: "E0E0E0")
        case 1..<2500:
            return Color(hex: "C8E6C9")
        case 2500..<5000:
            return Color(hex: "81C784")
        case 5000..<7500:
            return Color(hex: "4CAF50")
        case 7500..<10000:
            return Color(hex: "388E3C")
        default:
            return Color(hex: "2E7D32")
        }
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    HomeView()
        .environmentObject(HealthKitManager())
}
