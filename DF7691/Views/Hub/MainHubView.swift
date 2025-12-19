//
//  MainHubView.swift
//  DF7691
//

import SwiftUI

struct MainHubView: View {
    @ObservedObject var dataManager: DataManager
    @State private var showSettings = false
    @State private var selectedGame: GameType?
    @State private var animateCards = false
    @State private var navigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                AppBackground()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        // Header
                        headerSection
                        
                        // Progress overview
                        progressOverview
                        
                        // Game cards
                        gameCardsSection
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: GameType.self) { game in
                GameDetailView(gameType: game, dataManager: dataManager)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(dataManager: dataManager)
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                    animateCards = true
                }
            }
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome Back")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.7))
                
                Text("Choose Your Path")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
            }
            
            Spacer()
            
            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 22))
                    .foregroundColor(Color.glowWhite.opacity(0.8))
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(Color.mutedSteel.opacity(0.5))
                    )
            }
        }
    }
    
    private var progressOverview: some View {
        GameCard {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total Progress")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color.glowWhite.opacity(0.7))
                        
                        Text("\(dataManager.getTotalCompletedLevels()) Levels")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(Color.electricCyan)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Best Streak")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color.glowWhite.opacity(0.7))
                        
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(Color.softAmber)
                            Text("\(dataManager.appData.statistics.bestStreak)")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(Color.softAmber)
                        }
                    }
                }
                
                // Progress bar
                let totalLevels = Difficulty.allCases.reduce(0) { $0 + $1.levelCount } * GameType.allCases.count
                let completedLevels = dataManager.getTotalCompletedLevels()
                let progress = totalLevels > 0 ? Double(completedLevels) / Double(totalLevels) : 0
                
                VStack(spacing: 8) {
                    ProgressBar(progress: progress)
                    
                    HStack {
                        Text("\(completedLevels) of \(totalLevels) complete")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(Color.glowWhite.opacity(0.5))
                        Spacer()
                    }
                }
            }
            .padding(20)
        }
    }
    
    private var gameCardsSection: some View {
        VStack(spacing: 16) {
            ForEach(Array(GameType.allCases.enumerated()), id: \.element.id) { index, game in
                GameCardView(
                    gameType: game,
                    completedLevels: totalCompletedForGame(game),
                    totalLevels: Difficulty.allCases.reduce(0) { $0 + $1.levelCount }
                ) {
                    navigationPath.append(game)
                }
                .opacity(animateCards ? 1 : 0)
                .offset(y: animateCards ? 0 : 30)
                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.1), value: animateCards)
            }
        }
    }
    
    private func totalCompletedForGame(_ game: GameType) -> Int {
        Difficulty.allCases.reduce(0) { $0 + dataManager.getCompletedLevels(gameType: game, difficulty: $1) }
    }
}

// MARK: - Game Card View

struct GameCardView: View {
    let gameType: GameType
    let completedLevels: Int
    let totalLevels: Int
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            GameCard {
                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.electricCyan.opacity(0.3), Color.electricCyan.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: gameType.iconName)
                            .font(.system(size: 26))
                            .foregroundColor(Color.electricCyan)
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text(gameType.displayName)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(Color.glowWhite)
                        
                        Text(gameType.subtitle)
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundColor(Color.glowWhite.opacity(0.6))
                        
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Color.softAmber)
                            Text("\(completedLevels)/\(totalLevels)")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(Color.softAmber)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.electricCyan.opacity(0.6))
                }
                .padding(20)
            }
        }
        .buttonStyle(GameCardButtonStyle())
    }
}

#Preview {
    MainHubView(dataManager: DataManager.shared)
}

