//
//  DailyWalkApp.swift
//  DailyWalk
//
//  Created by Naveennaidu Mummana on 19/11/25.
//

import SwiftUI

@main
struct DailyWalkApp: App {
    @State private var healthManager = HealthDataManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(healthManager)
        }
    }
}
