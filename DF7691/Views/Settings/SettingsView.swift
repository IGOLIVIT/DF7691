//
//  SettingsView.swift
//  DF7691
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Settings")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(Color.glowWhite)
                    
                    Spacer()
                    
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(Color.mutedSteel)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 24)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Statistics section
                        statisticsSection
                        
                        // Reset section
                        resetSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .alert("Reset Progress", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                dataManager.resetProgress()
            }
        } message: {
            Text("This will reset all your game progress and statistics. This action cannot be undone.")
        }
    }
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color.glowWhite)
            
            GameCard {
                VStack(spacing: 0) {
                    StatRow(
                        icon: "checkmark.circle.fill",
                        iconColor: Color.softAmber,
                        title: "Levels Completed",
                        value: "\(dataManager.appData.statistics.totalLevelsCompleted)"
                    )
                    
                    Divider()
                        .background(Color.mutedSteel)
                        .padding(.horizontal, 16)
                    
                    StatRow(
                        icon: "flame.fill",
                        iconColor: Color.softAmber,
                        title: "Best Streak",
                        value: "\(dataManager.appData.statistics.bestStreak) days"
                    )
                    
                    Divider()
                        .background(Color.mutedSteel)
                        .padding(.horizontal, 16)
                    
                    StatRow(
                        icon: "play.circle.fill",
                        iconColor: Color.electricCyan,
                        title: "Total Sessions",
                        value: "\(dataManager.appData.statistics.totalSessions)"
                    )
                    
                    Divider()
                        .background(Color.mutedSteel)
                        .padding(.horizontal, 16)
                    
                    StatRow(
                        icon: "calendar",
                        iconColor: Color.electricCyan,
                        title: "Current Streak",
                        value: "\(dataManager.appData.statistics.currentStreak) days"
                    )
                }
            }
            
            // Game-specific stats
            Text("Game Progress")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color.glowWhite)
                .padding(.top, 8)
            
            GameCard {
                VStack(spacing: 0) {
                    ForEach(Array(GameType.allCases.enumerated()), id: \.element.id) { index, game in
                        let completed = Difficulty.allCases.reduce(0) { 
                            $0 + dataManager.getCompletedLevels(gameType: game, difficulty: $1) 
                        }
                        let total = Difficulty.allCases.reduce(0) { $0 + $1.levelCount }
                        
                        GameStatRow(
                            icon: game.iconName,
                            title: game.displayName,
                            completed: completed,
                            total: total
                        )
                        
                        if index < GameType.allCases.count - 1 {
                            Divider()
                                .background(Color.mutedSteel)
                                .padding(.horizontal, 16)
                        }
                    }
                }
            }
        }
    }
    
    private var resetSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Data")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color.glowWhite)
            
            Button(action: { showResetConfirmation = true }) {
                HStack {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 18))
                    
                    Text("Reset Progress")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                    
                    Spacer()
                }
                .foregroundColor(.red)
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.mutedSteel.opacity(0.3))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.red.opacity(0.3), lineWidth: 1)
                        )
                )
            }
        }
    }
}

// MARK: - Stat Row

struct StatRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(iconColor)
                .frame(width: 32)
            
            Text(title)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(Color.glowWhite.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(Color.glowWhite)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

// MARK: - Game Stat Row

struct GameStatRow: View {
    let icon: String
    let title: String
    let completed: Int
    let total: Int
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(Color.electricCyan)
                .frame(width: 32)
            
            Text(title)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundColor(Color.glowWhite.opacity(0.8))
            
            Spacer()
            
            HStack(spacing: 4) {
                Text("\(completed)")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color.softAmber)
                Text("/")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.5))
                Text("\(total)")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.7))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

#Preview {
    SettingsView(dataManager: DataManager.shared)
}


