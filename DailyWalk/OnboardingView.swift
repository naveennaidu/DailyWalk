import SwiftUI

struct OnboardingView: View {
    var healthKitManager = HealthKitManager.shared
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                // Icon or Image
                Image(systemName: "figure.walk")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.green, .mint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .padding()
                    .background(
                        Circle()
                            .fill(Color.green.opacity(0.1))
                            .frame(width: 160, height: 160)
                    )
                
                // Title
                Text("DailyWalk")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                // Description
                Text("Track your daily steps and visualize your progress with a beautiful contribution graph.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                // Button
                Button(action: {
                    healthKitManager.requestAuthorization { success, error in
                        if success {
                            withAnimation {
                                hasCompletedOnboarding = true
                            }
                        } else {
                            alertMessage = error?.localizedDescription ?? "Unknown error occurred"
                            showingAlert = true
                        }
                    }
                }) {
                    HStack {
                        Image(systemName: "heart.text.square.fill")
                        Text("Connect My Health Kit Data")
                    }
                    .font(.headline)
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(15)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 50)
            }
        }
        .alert("Authorization Failed", isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
}

#Preview {
    OnboardingView()
}
