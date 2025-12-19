//
//  OnboardingView.swift
//  DF7691
//

import SwiftUI

struct OnboardingView: View {
    @ObservedObject var dataManager: DataManager
    @State private var currentPage = 0
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    OnboardingPage1(isAnimating: $isAnimating)
                        .tag(0)
                    
                    OnboardingPage2(isAnimating: $isAnimating)
                        .tag(1)
                    
                    OnboardingPage3(isAnimating: $isAnimating)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                VStack(spacing: 24) {
                    // Page indicators
                    HStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { index in
                            Capsule()
                                .fill(index == currentPage ? Color.electricCyan : Color.mutedSteel)
                                .frame(width: index == currentPage ? 24 : 8, height: 8)
                                .animation(.easeInOut(duration: 0.3), value: currentPage)
                        }
                    }
                    
                    // Button
                    Button(action: {
                        if currentPage < 2 {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        } else {
                            dataManager.completeOnboarding()
                        }
                    }) {
                        Text(currentPage < 2 ? "Continue" : "Begin Journey")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 32)
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Onboarding Page 1

struct OnboardingPage1: View {
    @Binding var isAnimating: Bool
    @State private var particlePositions: [CGPoint] = []
    @State private var showParticles = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animation area
            ZStack {
                // Falling path animation
                FallingPathAnimation(isAnimating: isAnimating)
                    .frame(height: 280)
            }
            .frame(maxWidth: .infinity)
            
            VStack(spacing: 16) {
                Text("Every Choice Matters")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: isAnimating)
                
                Text("Your decisions create unique pathways\nthrough gravity and motion")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.5), value: isAnimating)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
    }
}

// MARK: - Falling Path Animation

struct FallingPathAnimation: View {
    var isAnimating: Bool
    @State private var particles: [PathParticle] = []
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Draw branching paths
                Path { path in
                    let centerX = geometry.size.width / 2
                    let startY: CGFloat = 20
                    let endY = geometry.size.height - 20
                    
                    // Main trunk
                    path.move(to: CGPoint(x: centerX, y: startY))
                    path.addLine(to: CGPoint(x: centerX, y: startY + 60))
                    
                    // Left branch
                    path.move(to: CGPoint(x: centerX, y: startY + 60))
                    path.addQuadCurve(
                        to: CGPoint(x: centerX - 80, y: endY),
                        control: CGPoint(x: centerX - 40, y: startY + 140)
                    )
                    
                    // Right branch
                    path.move(to: CGPoint(x: centerX, y: startY + 60))
                    path.addQuadCurve(
                        to: CGPoint(x: centerX + 80, y: endY),
                        control: CGPoint(x: centerX + 40, y: startY + 140)
                    )
                    
                    // Center branch
                    path.move(to: CGPoint(x: centerX, y: startY + 60))
                    path.addLine(to: CGPoint(x: centerX, y: endY))
                }
                .stroke(
                    LinearGradient(
                        colors: [Color.electricCyan.opacity(0.6), Color.electricCyan.opacity(0.2)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round)
                )
                
                // Nodes
                ForEach(0..<5, id: \.self) { index in
                    let positions = nodePositions(for: index, in: geometry.size)
                    Circle()
                        .fill(Color.electricCyan)
                        .frame(width: 12, height: 12)
                        .glow(color: .electricCyan, radius: 8)
                        .position(positions)
                        .opacity(isAnimating ? 1 : 0)
                        .scaleEffect(isAnimating ? 1 : 0.5)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * 0.15), value: isAnimating)
                }
                
                // Animated falling particle
                ForEach(particles) { particle in
                    Circle()
                        .fill(Color.softAmber)
                        .frame(width: 8, height: 8)
                        .glow(color: .softAmber, radius: 6)
                        .position(particle.position)
                }
            }
            .onAppear {
                startParticleAnimation(in: geometry.size)
            }
        }
    }
    
    private func nodePositions(for index: Int, in size: CGSize) -> CGPoint {
        let centerX = size.width / 2
        let startY: CGFloat = 20
        let endY = size.height - 20
        
        switch index {
        case 0: return CGPoint(x: centerX, y: startY)
        case 1: return CGPoint(x: centerX, y: startY + 60)
        case 2: return CGPoint(x: centerX - 80, y: endY)
        case 3: return CGPoint(x: centerX, y: endY)
        case 4: return CGPoint(x: centerX + 80, y: endY)
        default: return .zero
        }
    }
    
    private func startParticleAnimation(in size: CGSize) {
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            let centerX = size.width / 2
            let startY: CGFloat = 20
            let endY = size.height - 20
            
            let particle = PathParticle(position: CGPoint(x: centerX, y: startY))
            particles.append(particle)
            
            let destinations = [
                CGPoint(x: centerX - 80, y: endY),
                CGPoint(x: centerX, y: endY),
                CGPoint(x: centerX + 80, y: endY)
            ]
            let destination = destinations.randomElement()!
            
            withAnimation(.easeIn(duration: 1.5)) {
                if let index = particles.firstIndex(where: { $0.id == particle.id }) {
                    particles[index].position = destination
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                particles.removeAll { $0.id == particle.id }
            }
        }
    }
}

struct PathParticle: Identifiable {
    let id = UUID()
    var position: CGPoint
}

// MARK: - Onboarding Page 2

struct OnboardingPage2: View {
    @Binding var isAnimating: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Glowing nodes animation
            GlowingNodesAnimation(isAnimating: isAnimating)
                .frame(height: 280)
            
            VStack(spacing: 16) {
                Text("Find Your Direction")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: isAnimating)
                
                Text("Navigate through challenges with precision\nand perfect timing")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.5), value: isAnimating)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
    }
}

struct GlowingNodesAnimation: View {
    var isAnimating: Bool
    @State private var glowingIndex = 0
    
    let nodeCount = 7
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Connection lines
                ForEach(0..<nodeCount - 1, id: \.self) { index in
                    let start = nodePosition(index: index, totalNodes: nodeCount, in: geometry.size)
                    let end = nodePosition(index: index + 1, totalNodes: nodeCount, in: geometry.size)
                    
                    Path { path in
                        path.move(to: start)
                        path.addLine(to: end)
                    }
                    .stroke(
                        Color.electricCyan.opacity(glowingIndex >= index ? 0.6 : 0.2),
                        lineWidth: 2
                    )
                }
                
                // Nodes
                ForEach(0..<nodeCount, id: \.self) { index in
                    let position = nodePosition(index: index, totalNodes: nodeCount, in: geometry.size)
                    let isGlowing = index <= glowingIndex
                    
                    Circle()
                        .fill(isGlowing ? Color.softAmber : Color.mutedSteel)
                        .frame(width: 20, height: 20)
                        .glow(color: isGlowing ? .softAmber : .clear, radius: isGlowing ? 12 : 0)
                        .position(position)
                        .scaleEffect(isGlowing ? 1.1 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: glowingIndex)
                }
            }
            .onAppear {
                startGlowSequence()
            }
        }
    }
    
    private func nodePosition(index: Int, totalNodes: Int, in size: CGSize) -> CGPoint {
        let padding: CGFloat = 40
        let availableWidth = size.width - (padding * 2)
        let spacing = availableWidth / CGFloat(totalNodes - 1)
        
        let x = padding + CGFloat(index) * spacing
        let y = size.height / 2 + sin(CGFloat(index) * 0.8) * 40
        
        return CGPoint(x: x, y: y)
    }
    
    private func startGlowSequence() {
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
            withAnimation {
                glowingIndex += 1
                if glowingIndex >= nodeCount {
                    glowingIndex = 0
                }
            }
        }
    }
}

// MARK: - Onboarding Page 3

struct OnboardingPage3: View {
    @Binding var isAnimating: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Branching trajectories animation
            BranchingAnimation(isAnimating: isAnimating)
                .frame(height: 280)
            
            VStack(spacing: 16) {
                Text("Master Your Journey")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(Color.glowWhite)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: isAnimating)
                
                Text("Progress through difficulties and unlock\nnew visual experiences")
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(Color.glowWhite.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .opacity(isAnimating ? 1 : 0)
                    .offset(y: isAnimating ? 0 : 20)
                    .animation(.easeOut(duration: 0.6).delay(0.5), value: isAnimating)
            }
            .padding(.horizontal, 32)
            
            Spacer()
            Spacer()
        }
    }
}

struct BranchingAnimation: View {
    var isAnimating: Bool
    @State private var activePathIndex = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Draw multiple branching paths
                ForEach(0..<5, id: \.self) { pathIndex in
                    BranchPath(
                        pathIndex: pathIndex,
                        size: geometry.size,
                        isActive: pathIndex <= activePathIndex
                    )
                }
                
                // Center origin node
                Circle()
                    .fill(Color.electricCyan)
                    .frame(width: 24, height: 24)
                    .glow(color: .electricCyan, radius: 12)
                    .position(x: geometry.size.width / 2, y: 40)
                
                // End nodes
                ForEach(0..<5, id: \.self) { index in
                    let x = geometry.size.width * (0.1 + CGFloat(index) * 0.2)
                    Circle()
                        .fill(index <= activePathIndex ? Color.softAmber : Color.mutedSteel)
                        .frame(width: 16, height: 16)
                        .glow(color: index <= activePathIndex ? .softAmber : .clear, radius: 8)
                        .position(x: x, y: geometry.size.height - 40)
                        .scaleEffect(index <= activePathIndex ? 1.2 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.6).delay(Double(index) * 0.1), value: activePathIndex)
                }
            }
            .onAppear {
                startPathAnimation()
            }
        }
    }
    
    private func startPathAnimation() {
        Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                activePathIndex = (activePathIndex + 1) % 6
            }
        }
    }
}

struct BranchPath: View {
    let pathIndex: Int
    let size: CGSize
    let isActive: Bool
    
    var body: some View {
        Path { path in
            let startX = size.width / 2
            let startY: CGFloat = 40
            let endX = size.width * (0.1 + CGFloat(pathIndex) * 0.2)
            let endY = size.height - 40
            
            let controlY = (startY + endY) / 2
            let controlX = (startX + endX) / 2 + (CGFloat(pathIndex) - 2) * 20
            
            path.move(to: CGPoint(x: startX, y: startY))
            path.addQuadCurve(
                to: CGPoint(x: endX, y: endY),
                control: CGPoint(x: controlX, y: controlY)
            )
        }
        .stroke(
            LinearGradient(
                colors: [
                    isActive ? Color.electricCyan : Color.mutedSteel.opacity(0.4),
                    isActive ? Color.softAmber : Color.mutedSteel.opacity(0.2)
                ],
                startPoint: .top,
                endPoint: .bottom
            ),
            style: StrokeStyle(lineWidth: isActive ? 3 : 1, lineCap: .round)
        )
        .animation(.easeInOut(duration: 0.5), value: isActive)
    }
}

#Preview {
    OnboardingView(dataManager: DataManager.shared)
}


