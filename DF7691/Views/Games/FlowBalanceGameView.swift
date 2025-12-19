//
//  FlowBalanceGameView.swift
//  DF7691
//

import SwiftUI

struct FlowBalanceGameView: View {
    let level: Int
    let difficulty: Difficulty
    @ObservedObject var dataManager: DataManager
    var initialSize: CGSize = .zero
    @Environment(\.dismiss) private var dismiss
    
    @State private var gameState = FlowBalanceGameState()
    @State private var showLevelComplete = false
    @State private var showGameOver = false
    @State private var timer: Timer?
    @State private var hasStarted = false
    
    private var gameAreaSize: CGSize {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        return CGSize(width: screenWidth, height: screenHeight - 300)
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                // Game header
                gameHeader
                
                Spacer()
                
                // Main game area
                ZStack {
                    // Balance beam
                    balanceBeam(in: gameAreaSize)
                    
                    // Left container
                    containerView(
                        fillLevel: gameState.leftLevel,
                        isActive: true,
                        position: CGPoint(x: gameAreaSize.width * 0.25, y: gameAreaSize.height * 0.3)
                    )
                    
                    // Right container
                    containerView(
                        fillLevel: gameState.rightLevel,
                        isActive: true,
                        position: CGPoint(x: gameAreaSize.width * 0.75, y: gameAreaSize.height * 0.3)
                    )
                    
                    // Incoming streams
                    ForEach(gameState.incomingStreams) { stream in
                        streamView(stream: stream, in: gameAreaSize)
                    }
                    
                    // Balance indicator
                    balanceIndicator(in: gameAreaSize)
                    
                    // Touch areas for adjusting flow
                    HStack(spacing: 0) {
                        // Left side touch
                        Rectangle()
                            .fill(Color.clear)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { _ in
                                        gameState.isAdjustingLeft = true
                                    }
                                    .onEnded { _ in
                                        gameState.isAdjustingLeft = false
                                    }
                            )
                        
                        // Right side touch
                        Rectangle()
                            .fill(Color.clear)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { _ in
                                        gameState.isAdjustingRight = true
                                    }
                                    .onEnded { _ in
                                        gameState.isAdjustingRight = false
                                    }
                            )
                    }
                }
                .frame(height: gameAreaSize.height)
                
                // Progress bar
                VStack(spacing: 8) {
                    HStack {
                        Text("Time")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(Color.glowWhite.opacity(0.6))
                        
                        Spacer()
                        
                        Text("\(Int(gameState.timeRemaining))s")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(Color.electricCyan)
                    }
                    
                    ProgressBar(progress: gameState.timeRemaining / gameState.totalTime)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                // Controls hint
                Text("Hold left or right to redirect flow")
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
    
    private func balanceBeam(in size: CGSize) -> some View {
        let angle = (gameState.leftLevel - gameState.rightLevel) * 15
        
        return ZStack {
            // Pivot point
            Circle()
                .fill(Color.mutedSteel)
                .frame(width: 20, height: 20)
                .position(x: size.width / 2, y: size.height * 0.6)
            
            // Beam
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: [Color.electricCyan.opacity(0.6), Color.electricCyan.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: size.width * 0.7, height: 8)
                .rotationEffect(.degrees(angle))
                .position(x: size.width / 2, y: size.height * 0.6)
        }
    }
    
    private func containerView(fillLevel: Double, isActive: Bool, position: CGPoint) -> some View {
        ZStack(alignment: .bottom) {
            // Container outline
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.electricCyan.opacity(0.5), lineWidth: 2)
                .frame(width: 80, height: 120)
            
            // Fill level
            RoundedRectangle(cornerRadius: 10)
                .fill(
                    LinearGradient(
                        colors: [Color.electricCyan.opacity(0.6), Color.softAmber.opacity(0.6)],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                )
                .frame(width: 76, height: max(0, min(116, 116 * CGFloat(fillLevel))))
                .animation(.easeInOut(duration: 0.1), value: fillLevel)
            
            // Target zone indicator
            Rectangle()
                .fill(Color.softAmber)
                .frame(width: 80, height: 2)
                .offset(y: -116 * 0.5 + 60) // Middle of container
        }
        .position(position)
    }
    
    private func streamView(stream: FlowStream, in size: CGSize) -> some View {
        let startY: CGFloat = 0
        let endY = size.height * 0.3 - 60
        
        let xPosition: CGFloat = stream.targetSide == .left ? 
            size.width * 0.25 : size.width * 0.75
        
        return ZStack {
            // Stream particles
            ForEach(0..<5, id: \.self) { i in
                Circle()
                    .fill(stream.targetSide == .left ? Color.electricCyan : Color.softAmber)
                    .frame(width: 8, height: 8)
                    .glow(color: stream.targetSide == .left ? .electricCyan : .softAmber, radius: 4)
                    .offset(y: CGFloat(i) * 30 + stream.animationOffset)
                    .opacity(stream.isActive ? 1 : 0.3)
            }
        }
        .position(x: xPosition, y: (startY + endY) / 2)
        .animation(.linear(duration: 0.1), value: stream.animationOffset)
    }
    
    private func balanceIndicator(in size: CGSize) -> some View {
        let balance = abs(gameState.leftLevel - gameState.rightLevel)
        let isBalanced = balance < 0.15
        
        return VStack(spacing: 8) {
            Image(systemName: isBalanced ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .font(.system(size: 24))
                .foregroundColor(isBalanced ? Color.softAmber : Color.electricCyan)
            
            Text(isBalanced ? "Balanced" : "Adjust Flow")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(isBalanced ? Color.softAmber : Color.electricCyan)
        }
        .position(x: size.width / 2, y: size.height * 0.8)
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
                    
                    Text("Balance Accuracy: \(Int(gameState.balanceAccuracy * 100))%")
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
                
                Text("Overflow!")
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
        gameState = FlowBalanceGameState()
        gameState.gameAreaSize = size
        
        // Set time based on difficulty
        let baseTime: Double = 30
        gameState.totalTime = baseTime + Double(level * 5) - (difficulty.speedMultiplier * 10)
        gameState.timeRemaining = gameState.totalTime
        
        // Initialize streams
        gameState.incomingStreams = [
            FlowStream(targetSide: .left, flowRate: 0.01 * difficulty.speedMultiplier),
            FlowStream(targetSide: .right, flowRate: 0.01 * difficulty.speedMultiplier)
        ]
        
        // Start with balanced levels
        gameState.leftLevel = 0.5
        gameState.rightLevel = 0.5
        
        startGameLoop()
    }
    
    private func resetLevel() {
        timer?.invalidate()
        if let size = gameState.gameAreaSize {
            setupLevel(size: size)
        }
    }
    
    private func startGameLoop() {
        timer = Timer.scheduledTimer(withTimeInterval: 1/60, repeats: true) { _ in
            updateGame()
        }
    }
    
    private func updateGame() {
        guard !gameState.isGameOver && !gameState.isLevelComplete else { return }
        
        // Update time
        gameState.timeRemaining -= 1/60
        
        if gameState.timeRemaining <= 0 {
            // Level complete!
            gameState.isLevelComplete = true
            timer?.invalidate()
            
            // Calculate final score
            let baseScore = level * 100
            let accuracyBonus = Int(gameState.balanceAccuracy * 200)
            gameState.score += baseScore + accuracyBonus
            
            dataManager.updateGameProgress(
                gameType: .flowBalance,
                difficulty: difficulty,
                level: level,
                completed: true,
                score: gameState.score
            )
            
            showLevelComplete = true
            return
        }
        
        // Update stream animations
        for i in 0..<gameState.incomingStreams.count {
            gameState.incomingStreams[i].animationOffset += 2
            if gameState.incomingStreams[i].animationOffset > 150 {
                gameState.incomingStreams[i].animationOffset = 0
            }
        }
        
        // Calculate flow rates with random variation
        let baseFlowRate = 0.002 * difficulty.speedMultiplier
        let randomVariation = Double.random(in: -0.001...0.001)
        
        // Apply incoming flow
        var leftInflow = baseFlowRate + randomVariation
        var rightInflow = baseFlowRate - randomVariation
        
        // User adjustments
        if gameState.isAdjustingLeft {
            leftInflow -= 0.005
            rightInflow += 0.003
        }
        if gameState.isAdjustingRight {
            rightInflow -= 0.005
            leftInflow += 0.003
        }
        
        // Update levels
        gameState.leftLevel += leftInflow
        gameState.rightLevel += rightInflow
        
        // Natural drain
        gameState.leftLevel -= 0.001
        gameState.rightLevel -= 0.001
        
        // Clamp levels
        gameState.leftLevel = max(0, min(1, gameState.leftLevel))
        gameState.rightLevel = max(0, min(1, gameState.rightLevel))
        
        // Check for overflow
        if gameState.leftLevel >= 1.0 || gameState.rightLevel >= 1.0 {
            gameState.isGameOver = true
            timer?.invalidate()
            showGameOver = true
            return
        }
        
        // Check for underflow (empty)
        if gameState.leftLevel <= 0 || gameState.rightLevel <= 0 {
            gameState.isGameOver = true
            timer?.invalidate()
            showGameOver = true
            return
        }
        
        // Update balance accuracy tracking
        let currentBalance = 1.0 - abs(gameState.leftLevel - gameState.rightLevel)
        gameState.balanceSamples.append(currentBalance)
        if gameState.balanceSamples.count > 180 { // 3 seconds of samples
            gameState.balanceSamples.removeFirst()
        }
        gameState.balanceAccuracy = gameState.balanceSamples.reduce(0, +) / Double(gameState.balanceSamples.count)
        
        // Score based on balance
        if abs(gameState.leftLevel - gameState.rightLevel) < 0.15 {
            gameState.score += 1
        }
    }
}

// MARK: - Game State

struct FlowBalanceGameState {
    var leftLevel: Double = 0.5
    var rightLevel: Double = 0.5
    var incomingStreams: [FlowStream] = []
    var score: Int = 0
    var timeRemaining: Double = 30
    var totalTime: Double = 30
    var isGameOver: Bool = false
    var isLevelComplete: Bool = false
    var isAdjustingLeft: Bool = false
    var isAdjustingRight: Bool = false
    var balanceSamples: [Double] = []
    var balanceAccuracy: Double = 1.0
    var gameAreaSize: CGSize?
}

struct FlowStream: Identifiable {
    let id = UUID()
    var targetSide: FlowSide
    var flowRate: Double
    var isActive: Bool = true
    var animationOffset: CGFloat = 0
}

enum FlowSide {
    case left, right
}

#Preview {
    FlowBalanceGameView(level: 1, difficulty: .easy, dataManager: DataManager.shared)
}

