//
//  GameWrapperView.swift
//  DF7691
//

import SwiftUI

struct GameWrapperView<Content: View>: View {
    let content: () -> Content
    @State private var isReady = false
    
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }
    
    var body: some View {
        ZStack {
            Color.deepNavy
                .ignoresSafeArea()
            
            if isReady {
                content()
                    .transition(.opacity)
            } else {
                ProgressView()
                    .tint(Color.electricCyan)
                    .scaleEffect(1.5)
            }
        }
        .onAppear {
            // Use a timer to check when view is truly visible
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeIn(duration: 0.2)) {
                    isReady = true
                }
            }
        }
    }
}

