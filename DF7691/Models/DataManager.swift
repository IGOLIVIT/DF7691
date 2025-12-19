//
//  DataManager.swift
//  DF7691
//

import Foundation
import SwiftUI
import Combine

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var appData: AppData {
        didSet {
            save()
        }
    }
    
    private let userDefaultsKey = "AppDataKey"
    
    private init() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode(AppData.self, from: data) {
            self.appData = decoded
        } else {
            self.appData = AppData()
        }
    }
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(appData) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    func completeOnboarding() {
        appData.hasCompletedOnboarding = true
        appData.statistics.recordSession()
    }
    
    func recordSession() {
        appData.statistics.recordSession()
    }
    
    func updateGameProgress(gameType: GameType, difficulty: Difficulty, level: Int, completed: Bool, score: Int) {
        appData.updateProgress(for: gameType, difficulty: difficulty, level: level, completed: completed, score: score)
    }
    
    func isLevelUnlocked(gameType: GameType, difficulty: Difficulty, level: Int) -> Bool {
        return appData.progress(for: gameType).isLevelUnlocked(difficulty: difficulty, level: level)
    }
    
    func getLevelProgress(gameType: GameType, difficulty: Difficulty, level: Int) -> LevelProgress {
        return appData.progress(for: gameType).levels[difficulty]?[level] ?? LevelProgress()
    }
    
    func getCompletedLevels(gameType: GameType, difficulty: Difficulty) -> Int {
        return appData.progress(for: gameType).completedLevels(for: difficulty)
    }
    
    func getTotalCompletedLevels() -> Int {
        return appData.pathControlProgress.totalCompletedLevels() +
               appData.dropPrecisionProgress.totalCompletedLevels() +
               appData.flowBalanceProgress.totalCompletedLevels()
    }
    
    func unlockTheme(_ theme: String) {
        appData.unlockedThemes.insert(theme)
    }
    
    func resetProgress() {
        let wasOnboarded = appData.hasCompletedOnboarding
        appData = AppData()
        appData.hasCompletedOnboarding = wasOnboarded
    }
}

