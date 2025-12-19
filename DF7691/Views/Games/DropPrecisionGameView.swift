//
//  DropPrecisionGameView.swift
//  DF7691
//

import SwiftUI

struct DropPrecisionGameView: View {
    let level: Int
    let difficulty: Difficulty
    @ObservedObject var dataManager: DataManager
    var initialSize: CGSize = .zero
    @Environment(\.dismiss) private var dismiss
    
    @State private var gameState = DropPrecisionGameState()
    @State private var showLevelComplete = false
    @State private var showGameOver = false
    @State private var timer: Timer?
    @State private var hasStarted = false
    
    private var gameAreaSize: CGSize {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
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
                    // Moving platform at top
                    if gameState.platformX > 0 {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.electricCyan.opacity(0.8))
                            .frame(width: 80, height: 20)
                            .position(x: gameState.platformX, y: 40)
                            .glow(color: .electricCyan, radius: 6)
                        
                        // Orb on platform (before drop)
                        if !gameState.isDropped {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [Color.softAmber, Color.softAmber.opacity(0.6)],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 12
                                    )
                                )
                                .frame(width: 24, height: 24)
                                .glow(color: .softAmber, radius: 8)
                                .position(x: gameState.platformX, y: 20)
                        }
                    }
                    
                    // Falling orb
                    if gameState.isDropped && !gameState.hasLanded {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color.softAmber, Color.softAmber.opacity(0.6)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 12
                                )
                            )
                            .frame(width: 24, height: 24)
                            .glow(color: .softAmber, radius: 8)
                            .position(gameState.orbPosition)
                    }
                    
                    // Obstacles (moving barriers)
                    ForEach(gameState.barriers) { barrier in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.mutedSteel.opacity(0.9))
                            .frame(width: barrier.width, height: 12)
                            .position(barrier.position)
                    }
                    
                    // Target zones at bottom
                    if !gameState.targets.isEmpty {
                        HStack(spacing: 8) {
                            ForEach(0..<gameState.targets.count, id: \.self) { index in
                                let target = gameState.targets[index]
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(target.isHit ? Color.softAmber.opacity(0.4) : Color.mutedSteel.opacity(0.4))
                                        .frame(height: 60)
                                    
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(target.isHit ? Color.softAmber : Color.electricCyan.opacity(0.5), lineWidth: 2)
                                        .frame(height: 60)
                                    
                                    VStack(spacing: 4) {
                                        Text("\(target.points)")
                                            .font(.system(size: 18, weight: .bold, design: .rounded))
                                            .foregroundColor(target.isHit ? Color.softAmber : Color.electricCyan)
                                        
                                        if target.isHit {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(Color.softAmber)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.horizontal, 16)
                        .position(x: gameAreaSize.width / 2, y: gameAreaSize.height - 50)
                        
                        // Drops remaining indicator
                        HStack(spacing: 8) {
                            ForEach(0..<gameState.dropsRemaining, id: \.self) { _ in
                                Circle()
                                    .fill(Color.softAmber)
                                    .frame(width: 12, height: 12)
                                    .glow(color: .softAmber, radius: 4)
                            }
                            ForEach(0..<(gameState.totalDrops - gameState.dropsRemaining), id: \.self) { _ in
                                Circle()
                                    .fill(Color.mutedSteel.opacity(0.5))
                                    .frame(width: 12, height: 12)
                            }
                        }
                        .position(x: gameAreaSize.width / 2, y: gameAreaSize.height - 120)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    TapGesture()
                        .onEnded { _ in
                            handleDrop(in: gameAreaSize)
                        }
                )
                
                // Controls hint
                Text("Tap to drop")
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
    
    private var levelCompleteOverlay: some View {
        ZStack {
            Color.deepNavy.opacity(0.9)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                AnimatedCheckmark()
                
                Text("Level Complete!")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                
                VStack(spacing: 8) {
                    Text("Score: \(gameState.score)")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.softAmber)
                    
                    let hitCount = gameState.targets.filter { $0.isHit }.count
                    Text("Targets Hit: \(hitCount)/\(gameState.targets.count)")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(Color.glowWhite.opacity(0.7))
                }
                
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
                
                Text("Out of Drops")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                
                VStack(spacing: 8) {
                    Text("Score: \(gameState.score)")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                        .foregroundColor(Color.glowWhite.opacity(0.7))
                    
                    let hitCount = gameState.targets.filter { $0.isHit }.count
                    Text("Targets Hit: \(hitCount)/\(gameState.targets.count)")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(Color.glowWhite.opacity(0.5))
                }
                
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
        gameState = DropPrecisionGameState()
        gameState.gameAreaSize = size
        gameState.platformX = size.width / 2
        gameState.platformDirection = 1
        
        // Set drops based on difficulty
        let baseDrops = 5
        gameState.totalDrops = baseDrops + (3 - Int(difficulty.speedMultiplier))
        gameState.dropsRemaining = gameState.totalDrops
        
        // Create targets
        let targetCount = min(3 + level / 2, 5)
        let points = [50, 100, 150, 100, 50]
        gameState.targets = []
        for i in 0..<targetCount {
            gameState.targets.append(DropTarget(points: points[i % points.count]))
        }
        
        // Create barriers based on level
        generateBarriers(size: size)
        
        startGameLoop(size: size)
    }
    
    private func generateBarriers(size: CGSize) {
        gameState.barriers = []
        
        let barrierCount = min(level, 4)
        let verticalSpacing = (size.height - 200) / CGFloat(barrierCount + 1)
        
        for i in 0..<barrierCount {
            let y = 100 + verticalSpacing * CGFloat(i + 1)
            let width = CGFloat.random(in: 60...120)
            let x = CGFloat.random(in: width/2...(size.width - width/2))
            
            let barrier = MovingBarrier(
                position: CGPoint(x: x, y: y),
                width: width,
                direction: i % 2 == 0 ? 1 : -1,
                speed: 1 + difficulty.speedMultiplier * 0.5
            )
            gameState.barriers.append(barrier)
        }
    }
    
    private func resetLevel() {
        timer?.invalidate()
        if let size = gameState.gameAreaSize {
            setupLevel(size: size)
        }
    }
    
    private func startGameLoop(size: CGSize) {
        timer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { _ in
            updateGame(size: size)
        }
    }
    
    private func updateGame(size: CGSize) {
        // Move platform
        let platformSpeed = 3.0 * difficulty.speedMultiplier
        gameState.platformX += CGFloat(platformSpeed) * CGFloat(gameState.platformDirection)
        
        if gameState.platformX > size.width - 50 {
            gameState.platformDirection = -1
        } else if gameState.platformX < 50 {
            gameState.platformDirection = 1
        }
        
        // Move barriers
        for i in 0..<gameState.barriers.count {
            let barrierSpeed = gameState.barriers[i].speed
            gameState.barriers[i].position.x += CGFloat(barrierSpeed) * CGFloat(gameState.barriers[i].direction)
            
            let halfWidth = gameState.barriers[i].width / 2
            if gameState.barriers[i].position.x > size.width - halfWidth {
                gameState.barriers[i].direction = -1
            } else if gameState.barriers[i].position.x < halfWidth {
                gameState.barriers[i].direction = 1
            }
        }
        
        // Update falling orb
        if gameState.isDropped && !gameState.hasLanded {
            gameState.orbVelocity += 0.3 // gravity
            gameState.orbPosition.y += gameState.orbVelocity
            
            // Check barrier collisions
            for barrier in gameState.barriers {
                let orbRect = CGRect(
                    x: gameState.orbPosition.x - 12,
                    y: gameState.orbPosition.y - 12,
                    width: 24,
                    height: 24
                )
                let barrierRect = CGRect(
                    x: barrier.position.x - barrier.width / 2,
                    y: barrier.position.y - 6,
                    width: barrier.width,
                    height: 12
                )
                
                if orbRect.intersects(barrierRect) {
                    // Bounce off barrier
                    gameState.orbVelocity = -gameState.orbVelocity * 0.5
                    gameState.orbPosition.x += CGFloat.random(in: -20...20)
                }
            }
            
            // Check if reached bottom
            if gameState.orbPosition.y > size.height - 80 {
                gameState.hasLanded = true
                checkTargetHit(size: size)
            }
        }
    }
    
    private func handleDrop(in size: CGSize) {
        guard !gameState.isDropped && gameState.dropsRemaining > 0 else { return }
        
        gameState.isDropped = true
        gameState.orbPosition = CGPoint(x: gameState.platformX, y: 60)
        gameState.orbVelocity = 0
        gameState.dropsRemaining -= 1
    }
    
    private func checkTargetHit(size: CGSize) {
        let targetWidth = (size.width - 32 - CGFloat(gameState.targets.count - 1) * 8) / CGFloat(gameState.targets.count)
        
        for i in 0..<gameState.targets.count {
            let targetX = 16 + targetWidth / 2 + CGFloat(i) * (targetWidth + 8)
            
            if abs(gameState.orbPosition.x - targetX) < targetWidth / 2 && !gameState.targets[i].isHit {
                gameState.targets[i].isHit = true
                gameState.score += gameState.targets[i].points
                break
            }
        }
        
        // Check win/lose conditions
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let allHit = gameState.targets.allSatisfy { $0.isHit }
            
            if allHit {
                // Level complete
                dataManager.updateGameProgress(
                    gameType: .dropPrecision,
                    difficulty: difficulty,
                    level: level,
                    completed: true,
                    score: gameState.score
                )
                showLevelComplete = true
            } else if gameState.dropsRemaining == 0 {
                // Game over
                showGameOver = true
            } else {
                // Reset for next drop
                gameState.isDropped = false
                gameState.hasLanded = false
            }
        }
    }
}

// MARK: - Game State

struct DropPrecisionGameState {
    var platformX: CGFloat = 0
    var platformDirection: Int = 1
    var orbPosition: CGPoint = .zero
    var orbVelocity: CGFloat = 0
    var isDropped: Bool = false
    var hasLanded: Bool = false
    var barriers: [MovingBarrier] = []
    var targets: [DropTarget] = []
    var score: Int = 0
    var dropsRemaining: Int = 5
    var totalDrops: Int = 5
    var gameAreaSize: CGSize?
}

struct MovingBarrier: Identifiable {
    let id = UUID()
    var position: CGPoint
    var width: CGFloat
    var direction: Int
    var speed: Double
}

struct DropTarget: Identifiable {
    let id = UUID()
    var points: Int
    var isHit: Bool = false
}

#Preview {
    DropPrecisionGameView(level: 1, difficulty: .easy, dataManager: DataManager.shared)
}

