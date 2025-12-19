//
//  GameModels.swift
//  DF7691
//

import Foundation

// MARK: - Difficulty

enum Difficulty: String, Codable, CaseIterable {
    case easy
    case medium
    case hard
    
    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
    
    var levelCount: Int {
        switch self {
        case .easy: return 5
        case .medium: return 7
        case .hard: return 10
        }
    }
    
    var speedMultiplier: Double {
        switch self {
        case .easy: return 1.0
        case .medium: return 1.5
        case .hard: return 2.0
        }
    }
}

// MARK: - Game Type

enum GameType: String, Codable, CaseIterable, Identifiable {
    case pathControl
    case dropPrecision
    case flowBalance
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .pathControl: return "Path Control"
        case .dropPrecision: return "Drop Precision"
        case .flowBalance: return "Flow Balance"
        }
    }
    
    var subtitle: String {
        switch self {
        case .pathControl: return "Guide through gravity"
        case .dropPrecision: return "Timing is everything"
        case .flowBalance: return "Maintain equilibrium"
        }
    }
    
    var iconName: String {
        switch self {
        case .pathControl: return "point.topleft.down.to.point.bottomright.curvepath.fill"
        case .dropPrecision: return "arrow.down.circle.fill"
        case .flowBalance: return "scalemass.fill"
        }
    }
}

// MARK: - Level Progress

struct LevelProgress: Codable, Equatable {
    var isCompleted: Bool = false
    var bestScore: Int = 0
    var attempts: Int = 0
}

// MARK: - Game Progress

struct GameProgress: Codable {
    var levels: [Difficulty: [Int: LevelProgress]] = [:]
    
    init() {
        for difficulty in Difficulty.allCases {
            levels[difficulty] = [:]
        }
    }
    
    mutating func updateLevel(difficulty: Difficulty, level: Int, completed: Bool, score: Int) {
        var levelProgress = levels[difficulty]?[level] ?? LevelProgress()
        levelProgress.attempts += 1
        if completed {
            levelProgress.isCompleted = true
            levelProgress.bestScore = max(levelProgress.bestScore, score)
        }
        levels[difficulty]?[level] = levelProgress
    }
    
    func isLevelUnlocked(difficulty: Difficulty, level: Int) -> Bool {
        if level == 1 { return true }
        return levels[difficulty]?[level - 1]?.isCompleted ?? false
    }
    
    func completedLevels(for difficulty: Difficulty) -> Int {
        return levels[difficulty]?.values.filter { $0.isCompleted }.count ?? 0
    }
    
    func totalCompletedLevels() -> Int {
        return Difficulty.allCases.reduce(0) { $0 + completedLevels(for: $1) }
    }
}

// MARK: - User Statistics

struct UserStatistics: Codable {
    var totalSessions: Int = 0
    var totalLevelsCompleted: Int = 0
    var bestStreak: Int = 0
    var currentStreak: Int = 0
    var lastPlayedDate: Date?
    
    mutating func recordSession() {
        totalSessions += 1
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastPlayed = lastPlayedDate {
            let lastPlayedDay = calendar.startOfDay(for: lastPlayed)
            let daysDifference = calendar.dateComponents([.day], from: lastPlayedDay, to: today).day ?? 0
            
            if daysDifference == 1 {
                currentStreak += 1
            } else if daysDifference > 1 {
                currentStreak = 1
            }
        } else {
            currentStreak = 1
        }
        
        bestStreak = max(bestStreak, currentStreak)
        lastPlayedDate = Date()
    }
    
    mutating func recordLevelCompletion() {
        totalLevelsCompleted += 1
    }
}

// MARK: - App Data

struct AppData: Codable {
    var hasCompletedOnboarding: Bool = false
    var statistics: UserStatistics = UserStatistics()
    var pathControlProgress: GameProgress = GameProgress()
    var dropPrecisionProgress: GameProgress = GameProgress()
    var flowBalanceProgress: GameProgress = GameProgress()
    var unlockedThemes: Set<String> = ["default"]
    var currentTheme: String = "default"
    
    mutating func getProgress(for gameType: GameType) -> GameProgress {
        switch gameType {
        case .pathControl: return pathControlProgress
        case .dropPrecision: return dropPrecisionProgress
        case .flowBalance: return flowBalanceProgress
        }
    }
    
    mutating func updateProgress(for gameType: GameType, difficulty: Difficulty, level: Int, completed: Bool, score: Int) {
        switch gameType {
        case .pathControl:
            pathControlProgress.updateLevel(difficulty: difficulty, level: level, completed: completed, score: score)
        case .dropPrecision:
            dropPrecisionProgress.updateLevel(difficulty: difficulty, level: level, completed: completed, score: score)
        case .flowBalance:
            flowBalanceProgress.updateLevel(difficulty: difficulty, level: level, completed: completed, score: score)
        }
        
        if completed {
            statistics.recordLevelCompletion()
        }
    }
    
    func progress(for gameType: GameType) -> GameProgress {
        switch gameType {
        case .pathControl: return pathControlProgress
        case .dropPrecision: return dropPrecisionProgress
        case .flowBalance: return flowBalanceProgress
        }
    }
}


