//
//  PathControlGameView.swift
//  DF7691
//

import SwiftUI

struct PathControlGameView: View {
    let level: Int
    let difficulty: Difficulty
    @ObservedObject var dataManager: DataManager
    var initialSize: CGSize = .zero
    @Environment(\.dismiss) private var dismiss
    
    @State private var gameState: PathControlGameState = PathControlGameState()
    @State private var showLevelComplete = false
    @State private var showGameOver = false
    @State private var timer: Timer?
    @State private var hasStarted = false
    
    private var gameAreaSize: CGSize {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        // Account for header (~60) and bottom hint (~60) and safe areas
        return CGSize(width: screenWidth, height: screenHeight - 200)
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                // Game header
                gameHeader
                
                // Game area
                ZStack {
                    // Obstacles
                    ForEach(gameState.obstacles) { obstacle in
                        Rectangle()
                            .fill(Color.mutedSteel)
                            .frame(width: obstacle.size.width, height: obstacle.size.height)
                            .position(obstacle.position)
                            .opacity(0.8)
                    }
                    
                    // Target zone
                    if gameState.targetZone.width > 0 {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.softAmber.opacity(0.3))
                            .frame(width: gameState.targetZone.width, height: gameState.targetZone.height)
                            .position(
                                x: gameState.targetZone.midX,
                                y: gameState.targetZone.midY
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.softAmber, lineWidth: 2)
                                    .frame(width: gameState.targetZone.width, height: gameState.targetZone.height)
                                    .position(
                                        x: gameState.targetZone.midX,
                                        y: gameState.targetZone.midY
                                    )
                            )
                            .glow(color: .softAmber, radius: 10)
                    }
                    
                    // Player orb
                    if gameState.orbPosition != .zero {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color.electricCyan, Color.electricCyan.opacity(0.6)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 15
                                )
                            )
                            .frame(width: 30, height: 30)
                            .glow(color: .electricCyan, radius: 12)
                            .position(gameState.orbPosition)
                        
                        // Gravity direction indicator
                        if !gameState.isGameOver && !gameState.isLevelComplete {
                            Image(systemName: gravityArrowIcon)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color.electricCyan.opacity(0.5))
                                .position(
                                    x: gameState.orbPosition.x + gravityIndicatorOffset.x,
                                    y: gameState.orbPosition.y + gravityIndicatorOffset.y
                                )
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    TapGesture()
                        .onEnded { _ in
                            handleTap()
                        }
                )
                
                // Controls hint
                Text("Tap to change gravity direction")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.5))
                    .padding(.bottom, 40)
            }
            
            // Level complete overlay
            if showLevelComplete {
                levelCompleteOverlay
            }
            
            // Game over overlay
            if showGameOver {
                gameOverOverlay
            }
        }
        .onAppear {
            if !hasStarted {
                hasStarted = true
                setupLevel(size: gameAreaSize)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private var gameHeader: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color.mutedSteel)
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("Level \(level)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                
                Text(difficulty.displayName)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.electricCyan)
            }
            
            Spacer()
            
            // Score
            VStack(alignment: .trailing, spacing: 2) {
                Text("Score")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.6))
                
                Text("\(gameState.score)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(Color.softAmber)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var gravityArrowIcon: String {
        switch gameState.gravityDirection {
        case .down: return "arrow.down"
        case .up: return "arrow.up"
        case .left: return "arrow.left"
        case .right: return "arrow.right"
        }
    }
    
    private var gravityIndicatorOffset: CGPoint {
        switch gameState.gravityDirection {
        case .down: return CGPoint(x: 0, y: 25)
        case .up: return CGPoint(x: 0, y: -25)
        case .left: return CGPoint(x: -25, y: 0)
        case .right: return CGPoint(x: 25, y: 0)
        }
    }
    
    private var levelCompleteOverlay: some View {
        ZStack {
            Color.deepNavy.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                AnimatedCheckmark()
                
                Text("Level Complete!")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                
                Text("Score: \(gameState.score)")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.softAmber)
                
                VStack(spacing: 12) {
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Continue")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    
                    Button(action: {
                        showLevelComplete = false
                        resetLevel()
                    }) {
                        Text("Play Again")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                .padding(.horizontal, 40)
                .padding(.top, 16)
            }
        }
    }
    
    private var gameOverOverlay: some View {
        ZStack {
            Color.deepNavy.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red.opacity(0.8))
                
                Text("Try Again")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                
                Text("Score: \(gameState.score)")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.7))
                
                VStack(spacing: 12) {
                    Button(action: {
                        showGameOver = false
                        resetLevel()
                    }) {
                        Text("Retry")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Exit")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                .padding(.horizontal, 40)
                .padding(.top, 16)
            }
        }
    }
    
    private func setupLevel(size: CGSize) {
        gameState = PathControlGameState()
        gameState.orbPosition = CGPoint(x: 50, y: size.height / 2)
        gameState.gameAreaSize = size
        
        // Set target zone
        gameState.targetZone = CGRect(
            x: size.width - 80,
            y: size.height / 2 - 40,
            width: 60,
            height: 80
        )
        
        // Generate obstacles based on level and difficulty
        generateObstacles(for: size)
        
        startGameLoop()
    }
    
    private func generateObstacles(for size: CGSize) {
        gameState.obstacles = []
        
        let baseCount = level + Int(difficulty.speedMultiplier)
        let obstacleCount = min(baseCount, 8)
        
        for i in 0..<obstacleCount {
            let xProgress = CGFloat(i + 1) / CGFloat(obstacleCount + 1)
            let x = size.width * xProgress
            
            let height: CGFloat = CGFloat.random(in: 40...120)
            let width: CGFloat = CGFloat.random(in: 20...40)
            
            let maxY = size.height - height - 40
            let y = CGFloat.random(in: 40...maxY)
            
            let obstacle = PathObstacle(
                position: CGPoint(x: x, y: y + height / 2),
                size: CGSize(width: width, height: height)
            )
            gameState.obstacles.append(obstacle)
        }
    }
    
    private func resetLevel() {
        timer?.invalidate()
        if let size = gameState.gameAreaSize {
            setupLevel(size: CGSize(width: size.width, height: size.height))
        }
    }
    
    private func startGameLoop() {
        timer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { _ in
            updateGame()
        }
    }
    
    private func updateGame() {
        guard !gameState.isGameOver && !gameState.isLevelComplete else { return }
        
        let speed = 2.5 * difficulty.speedMultiplier
        
        // Apply gravity
        switch gameState.gravityDirection {
        case .down:
            gameState.velocity.y += CGFloat(speed * 0.1)
        case .up:
            gameState.velocity.y -= CGFloat(speed * 0.1)
        case .left:
            gameState.velocity.x -= CGFloat(speed * 0.1)
        case .right:
            gameState.velocity.x += CGFloat(speed * 0.1)
        }
        
        // Apply velocity with damping
        gameState.velocity.x *= 0.98
        gameState.velocity.y *= 0.98
        
        // Clamp velocity
        let maxVelocity: CGFloat = 8
        gameState.velocity.x = max(-maxVelocity, min(maxVelocity, gameState.velocity.x))
        gameState.velocity.y = max(-maxVelocity, min(maxVelocity, gameState.velocity.y))
        
        // Update position
        gameState.orbPosition.x += gameState.velocity.x
        gameState.orbPosition.y += gameState.velocity.y
        
        // Check boundaries
        if let size = gameState.gameAreaSize {
            if gameState.orbPosition.x < 15 {
                gameState.orbPosition.x = 15
                gameState.velocity.x = -gameState.velocity.x * 0.5
            }
            if gameState.orbPosition.x > size.width - 15 {
                gameState.orbPosition.x = size.width - 15
                gameState.velocity.x = -gameState.velocity.x * 0.5
            }
            if gameState.orbPosition.y < 15 {
                gameState.orbPosition.y = 15
                gameState.velocity.y = -gameState.velocity.y * 0.5
            }
            if gameState.orbPosition.y > size.height - 15 {
                gameState.orbPosition.y = size.height - 15
                gameState.velocity.y = -gameState.velocity.y * 0.5
            }
        }
        
        // Check obstacle collisions
        for obstacle in gameState.obstacles {
            let orbRect = CGRect(
                x: gameState.orbPosition.x - 15,
                y: gameState.orbPosition.y - 15,
                width: 30,
                height: 30
            )
            let obstacleRect = CGRect(
                x: obstacle.position.x - obstacle.size.width / 2,
                y: obstacle.position.y - obstacle.size.height / 2,
                width: obstacle.size.width,
                height: obstacle.size.height
            )
            
            if orbRect.intersects(obstacleRect) {
                gameState.isGameOver = true
                timer?.invalidate()
                showGameOver = true
                return
            }
        }
        
        // Check target zone
        let orbRect = CGRect(
            x: gameState.orbPosition.x - 15,
            y: gameState.orbPosition.y - 15,
            width: 30,
            height: 30
        )
        
        if gameState.targetZone.contains(CGPoint(x: orbRect.midX, y: orbRect.midY)) {
            gameState.isLevelComplete = true
            timer?.invalidate()
            
            // Calculate score based on time and difficulty
            let baseScore = 100 * level
            let difficultyBonus = Int(difficulty.speedMultiplier * 50)
            gameState.score = baseScore + difficultyBonus
            
            // Save progress
            dataManager.updateGameProgress(
                gameType: .pathControl,
                difficulty: difficulty,
                level: level,
                completed: true,
                score: gameState.score
            )
            
            showLevelComplete = true
        }
        
        // Update score over time
        gameState.score += 1
    }
    
    private func handleTap() {
        guard !gameState.isGameOver && !gameState.isLevelComplete else { return }
        
        // Cycle through gravity directions
        switch gameState.gravityDirection {
        case .down:
            gameState.gravityDirection = .right
        case .right:
            gameState.gravityDirection = .up
        case .up:
            gameState.gravityDirection = .left
        case .left:
            gameState.gravityDirection = .down
        }
    }
}

// MARK: - Game State

struct PathControlGameState {
    var orbPosition: CGPoint = .zero
    var velocity: CGPoint = .zero
    var gravityDirection: GravityDirection = .down
    var obstacles: [PathObstacle] = []
    var targetZone: CGRect = .zero
    var score: Int = 0
    var isGameOver: Bool = false
    var isLevelComplete: Bool = false
    var gameAreaSize: CGSize?
}

enum GravityDirection {
    case up, down, left, right
}

struct PathObstacle: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGSize
}

#Preview {
    PathControlGameView(level: 1, difficulty: .easy, dataManager: DataManager.shared)
}

