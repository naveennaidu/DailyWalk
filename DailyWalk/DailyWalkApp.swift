//
//  DailyWalkApp.swift
//  DailyWalk
//
//  Created by Naveennaidu Mummana on 19/11/25.
//

import SwiftUI

@main
struct DailyWalkApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var healthKitManager = HealthKitManager()
    
    var body: some Scene {
        WindowGroup {
            if appState.hasCompletedOnboarding {
                HomeView()
                    .environmentObject(appState)
                    .environmentObject(healthKitManager)
            } else {
                OnboardingView()
                    .environmentObject(appState)
                    .environmentObject(healthKitManager)
            }
        }
    }
}
