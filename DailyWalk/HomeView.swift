import SwiftUI

struct HomeView: View {
    var healthKitManager = HealthKitManager.shared
    @State private var selectedDate: Date?
    @State private var selectedSteps: Int?
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    let daysInWeek = ["S", "M", "T", "W", "T", "F", "S"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading) {
                            Text(Date().formatted(.dateTime.month(.wide).year()))
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            Text("Your Activity")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        
                        // Current Day Summary
                        if let steps = healthKitManager.currentMonthSteps[Calendar.current.startOfDay(for: Date())] {
                            VStack(alignment: .trailing) {
                                Text("\(steps)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.green)
                                Text("Today")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding()
                    
                    // Contribution Graph
                    VStack(alignment: .leading, spacing: 10) {
                        // Days of Week Header
                        HStack(spacing: 4) {
                            ForEach(daysInWeek, id: \.self) { day in
                                Text(day)
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        
                        // Grid
                        LazyVGrid(columns: columns, spacing: 4) {
                            ForEach(daysInMonth(), id: \.self) { date in
                                if let date = date {
                                    let steps = healthKitManager.currentMonthSteps[date] ?? 0
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(color(for: steps))
                                        .aspectRatio(1, contentMode: .fit)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 4)
                                                .stroke(selectedDate == date ? Color.white : Color.clear, lineWidth: 2)
                                        )
                                        .onTapGesture {
                                            selectedDate = date
                                            selectedSteps = steps
                                        }
                                } else {
                                    Color.clear
                                        .aspectRatio(1, contentMode: .fit)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(UIColor.systemGray6).opacity(0.1))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Selected Day Detail
                    if let date = selectedDate, let steps = selectedSteps {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(date.formatted(.dateTime.weekday(.wide).day().month()))
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text("\(steps) steps")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.green, .mint],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            }
                            Spacer()
                        }
                        .padding()
                        .background(Color(UIColor.systemGray6).opacity(0.1))
                        .cornerRadius(15)
                        .padding(.horizontal)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                healthKitManager.fetchMonthStepCounts(for: Date())
            }
        }
    }
    
    // Helper to generate dates for the grid
    func daysInMonth() -> [Date?] {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month], from: now)
        guard let startOfMonth = calendar.date(from: components) else { return [] }
        
        let range = calendar.range(of: .day, in: .month, for: now)!
        let numDays = range.count
        
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        
        var days: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        
        for day in 1...numDays {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    // Color logic based on step count
    func color(for steps: Int) -> Color {
        if steps == 0 {
            return Color.gray.opacity(0.2)
        } else if steps < 3000 {
            return Color.green.opacity(0.3)
        } else if steps < 6000 {
            return Color.green.opacity(0.5)
        } else if steps < 10000 {
            return Color.green.opacity(0.7)
        } else {
            return Color.green
        }
    }
}

#Preview {
    HomeView()
}
