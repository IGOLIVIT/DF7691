//
//  GameDetailView.swift
//  DF7691
//

import SwiftUI

struct SelectedLevelItem: Identifiable {
    let id = UUID()
    let level: Int
}

struct GameDetailView: View {
    let gameType: GameType
    @ObservedObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedDifficulty: Difficulty = .easy
    @State private var selectedLevelItem: SelectedLevelItem?
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                // Custom navigation bar
                customNavBar
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // Game info header
                        gameHeader
                        
                        // Difficulty selector
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Difficulty")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(Color.glowWhite.opacity(0.7))
                            
                            DifficultySelector(selectedDifficulty: $selectedDifficulty)
                        }
                        
                        // Levels grid
                        levelSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(item: $selectedLevelItem) { item in
            gameView(for: item.level)
        }
    }
    
    @ViewBuilder
    private func gameView(for level: Int) -> some View {
        switch gameType {
        case .pathControl:
            PathControlGameView(
                level: level,
                difficulty: selectedDifficulty,
                dataManager: dataManager
            )
        case .dropPrecision:
            DropPrecisionGameView(
                level: level,
                difficulty: selectedDifficulty,
                dataManager: dataManager
            )
        case .flowBalance:
            FlowBalanceGameView(
                level: level,
                difficulty: selectedDifficulty,
                dataManager: dataManager
            )
        }
    }
    
    private var customNavBar: some View {
        HStack {
            Button(action: { dismiss() }) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Back")
                        .font(.system(size: 17, weight: .medium, design: .rounded))
                }
                .foregroundColor(Color.electricCyan)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.deepNavy.opacity(0.8))
    }
    
    private var gameHeader: some View {
        GameCard {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.electricCyan.opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: gameType.iconName)
                        .font(.system(size: 44))
                        .foregroundColor(Color.electricCyan)
                        .glow(color: .electricCyan, radius: 10)
                }
                
                VStack(spacing: 8) {
                    Text(gameType.displayName)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(Color.glowWhite)
                    
                    Text(gameDescription)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundColor(Color.glowWhite.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity)
        }
    }
    
    private var gameDescription: String {
        switch gameType {
        case .pathControl:
            return "Guide the orb through obstacles by controlling its trajectory. Tap to change direction and avoid barriers."
        case .dropPrecision:
            return "Release objects at the perfect moment to hit targets. Master timing to achieve precision drops."
        case .flowBalance:
            return "Maintain equilibrium by adjusting flow rates. Balance incoming and outgoing streams."
        }
    }
    
    private var levelSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Levels")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                
                Spacer()
                
                let completed = dataManager.getCompletedLevels(gameType: gameType, difficulty: selectedDifficulty)
                Text("\(completed)/\(selectedDifficulty.levelCount)")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color.softAmber)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 5), spacing: 20) {
                ForEach(1...selectedDifficulty.levelCount, id: \.self) { level in
                    let progress = dataManager.getLevelProgress(gameType: gameType, difficulty: selectedDifficulty, level: level)
                    let isUnlocked = dataManager.isLevelUnlocked(gameType: gameType, difficulty: selectedDifficulty, level: level)
                    
                    LevelCell(
                        level: level,
                        isUnlocked: isUnlocked,
                        isCompleted: progress.isCompleted,
                        bestScore: progress.bestScore
                    ) {
                        selectedLevelItem = SelectedLevelItem(level: level)
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.mutedSteel.opacity(0.3))
            )
        }
    }
    
}

#Preview {
    NavigationStack {
        GameDetailView(gameType: .pathControl, dataManager: DataManager.shared)
    }
}

