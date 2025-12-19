//
//  DesignSystem.swift
//  DF7691
//

import SwiftUI

// MARK: - Color Extensions (explicit definitions for CI/CD compatibility)

extension Color {
    /// Deep navy blue - primary background color (#0A1628)
    static let deepNavy = Color(red: 10/255, green: 22/255, blue: 40/255)
    
    /// Electric cyan - primary accent color (#00D4FF)
    static let electricCyan = Color(red: 0/255, green: 212/255, blue: 255/255)
    
    /// Soft amber - secondary accent color (#FFB347)
    static let softAmber = Color(red: 255/255, green: 179/255, blue: 71/255)
    
    /// Muted steel - supporting color (#2A3A4D)
    static let mutedSteel = Color(red: 42/255, green: 58/255, blue: 77/255)
    
    /// Glow white - text and highlights (#F0F4F8)
    static let glowWhite = Color(red: 240/255, green: 244/255, blue: 248/255)
}

// MARK: - Gradients

struct AppGradients {
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [Color.deepNavy, Color.mutedSteel.opacity(0.3), Color.deepNavy],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var cyanGlow: RadialGradient {
        RadialGradient(
            colors: [Color.electricCyan.opacity(0.4), Color.clear],
            center: .center,
            startRadius: 0,
            endRadius: 150
        )
    }
    
    static var amberGlow: RadialGradient {
        RadialGradient(
            colors: [Color.softAmber.opacity(0.4), Color.clear],
            center: .center,
            startRadius: 0,
            endRadius: 150
        )
    }
    
    static var buttonGradient: LinearGradient {
        LinearGradient(
            colors: [Color.electricCyan, Color.electricCyan.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var secondaryButtonGradient: LinearGradient {
        LinearGradient(
            colors: [Color.mutedSteel, Color.mutedSteel.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Button Styles

struct PrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundColor(Color.deepNavy)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isEnabled ? AppGradients.buttonGradient : LinearGradient(colors: [Color.mutedSteel], startPoint: .top, endPoint: .bottom))
                    .shadow(color: isEnabled ? Color.electricCyan.opacity(0.4) : Color.clear, radius: 12, x: 0, y: 4)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(isEnabled ? 1.0 : 0.5)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundColor(Color.glowWhite)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppGradients.secondaryButtonGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.electricCyan.opacity(0.3), lineWidth: 1)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct GameCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Card View

struct GameCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.mutedSteel.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.electricCyan.opacity(0.3), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
    }
}

// MARK: - Background View

struct AppBackground: View {
    @State private var animateGlow = false
    
    var body: some View {
        ZStack {
            Color.deepNavy
                .ignoresSafeArea()
            
            GeometryReader { geometry in
                // Subtle animated glow orbs
                Circle()
                    .fill(Color.electricCyan.opacity(0.08))
                    .frame(width: 300, height: 300)
                    .blur(radius: 80)
                    .offset(
                        x: animateGlow ? geometry.size.width * 0.6 : geometry.size.width * 0.3,
                        y: animateGlow ? geometry.size.height * 0.2 : geometry.size.height * 0.3
                    )
                
                Circle()
                    .fill(Color.softAmber.opacity(0.06))
                    .frame(width: 250, height: 250)
                    .blur(radius: 70)
                    .offset(
                        x: animateGlow ? geometry.size.width * 0.1 : geometry.size.width * 0.4,
                        y: animateGlow ? geometry.size.height * 0.7 : geometry.size.height * 0.6
                    )
            }
            
            // Subtle noise texture
            Rectangle()
                .fill(Color.glowWhite.opacity(0.02))
                .ignoresSafeArea()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                animateGlow = true
            }
        }
    }
}

// MARK: - Progress Bar

struct ProgressBar: View {
    let progress: Double
    var height: CGFloat = 8
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(Color.mutedSteel)
                
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [Color.electricCyan, Color.softAmber],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * CGFloat(min(max(progress, 0), 1)))
                    .shadow(color: Color.electricCyan.opacity(0.5), radius: 4, x: 0, y: 0)
            }
        }
        .frame(height: height)
    }
}

// MARK: - Glow Effect Modifier

struct GlowEffect: ViewModifier {
    var color: Color
    var radius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.5), radius: radius / 2)
            .shadow(color: color.opacity(0.3), radius: radius)
    }
}

extension View {
    func glow(color: Color = .electricCyan, radius: CGFloat = 10) -> some View {
        modifier(GlowEffect(color: color, radius: radius))
    }
}

// MARK: - Animated Checkmark

struct AnimatedCheckmark: View {
    @State private var isAnimating = false
    
    var body: some View {
        Image(systemName: "checkmark.circle.fill")
            .font(.system(size: 60))
            .foregroundColor(Color.softAmber)
            .scaleEffect(isAnimating ? 1.0 : 0.5)
            .opacity(isAnimating ? 1.0 : 0.0)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    isAnimating = true
                }
            }
    }
}

// MARK: - Level Cell

struct LevelCell: View {
    let level: Int
    let isUnlocked: Bool
    let isCompleted: Bool
    let bestScore: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            isCompleted ? Color.softAmber.opacity(0.2) :
                            isUnlocked ? Color.electricCyan.opacity(0.2) :
                            Color.mutedSteel.opacity(0.3)
                        )
                        .frame(width: 60, height: 60)
                    
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.softAmber)
                    } else if isUnlocked {
                        Text("\(level)")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(Color.electricCyan)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 18))
                            .foregroundColor(Color.mutedSteel)
                    }
                }
                .overlay(
                    Circle()
                        .stroke(
                            isCompleted ? Color.softAmber.opacity(0.5) :
                            isUnlocked ? Color.electricCyan.opacity(0.5) :
                            Color.clear,
                            lineWidth: 2
                        )
                )
                
                if isCompleted && bestScore > 0 {
                    Text("\(bestScore)")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(Color.glowWhite.opacity(0.7))
                }
            }
        }
        .disabled(!isUnlocked)
    }
}

// MARK: - Difficulty Selector

struct DifficultySelector: View {
    @Binding var selectedDifficulty: Difficulty
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedDifficulty = difficulty
                    }
                }) {
                    Text(difficulty.displayName)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(selectedDifficulty == difficulty ? Color.deepNavy : Color.glowWhite)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedDifficulty == difficulty ? Color.electricCyan : Color.mutedSteel.opacity(0.5))
                        )
                }
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.mutedSteel.opacity(0.3))
        )
    }
}

