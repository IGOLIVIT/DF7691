//
//  ContentView.swift
//  DF7691
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var dataManager = DataManager.shared
    @State private var isLoading = true
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            // Always show base background color to prevent white flash
            Color.deepNavy
                .ignoresSafeArea()
            
            if showSplash {
                splashScreen
            } else if !dataManager.appData.hasCompletedOnboarding {
                OnboardingView(dataManager: dataManager)
                    .transition(.opacity)
            } else {
                MainHubView(dataManager: dataManager)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: showSplash)
        .animation(.easeInOut(duration: 0.5), value: dataManager.appData.hasCompletedOnboarding)
        .onAppear {
            // Show splash for a brief moment
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    showSplash = false
                }
            }
            
            // Record session if already onboarded
            if dataManager.appData.hasCompletedOnboarding {
                dataManager.recordSession()
            }
        }
    }
    
    private var splashScreen: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 24) {
                // Animated logo
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Color.electricCyan.opacity(0.2))
                        .frame(width: 140, height: 140)
                        .blur(radius: 20)
                    
                    // Inner circle
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.electricCyan.opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 20,
                                endRadius: 60
                            )
                        )
                        .frame(width: 120, height: 120)
                    
                    // Branching paths icon
                    Image(systemName: "point.topleft.down.to.point.bottomright.curvepath.fill")
                        .font(.system(size: 50))
                        .foregroundColor(Color.electricCyan)
                        .glow(color: .electricCyan, radius: 15)
                }
                .scaleEffect(isLoading ? 0.9 : 1.0)
                .animation(
                    .easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                    value: isLoading
                )
            }
        }
        .onAppear {
            isLoading = true
        }
    }
}

#Preview {
    ContentView()
}
