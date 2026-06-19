//
//  LaunchAnimationView.swift
//  Xperiment
//
//  Created by Copilot on 18/06/26.
//

import SwiftUI

/// A simple slow-motion "app opening" launch animation that displays the app name "HIGI"
/// and then calls `onFinished` when the animation completes.
struct LaunchAnimationView: View {
    var onFinished: (() -> Void)?

    @State private var scale: CGFloat = 0.7
    @State private var opacity: Double = 0
    @State private var rotation: Double = -8
    @State private var blur: CGFloat = 8
    @State private var textOffset: CGFloat = 0

    // total time before we transition to the app content
    private let totalDuration: TimeInterval = 3.0

    var body: some View {
        ZStack {
            // Use the project's AccentColor if available, otherwise fallback to black
            Color("AccentColor")
                .ignoresSafeArea()

            VStack {
                Spacer()

                Text("HIGI")
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.white, Color.white.opacity(0.85)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 6)
                    .scaleEffect(scale)
                    .opacity(opacity)
                    .rotationEffect(.degrees(rotation))
                    .blur(radius: blur)
                    .offset(y: textOffset)

                Spacer()

                // subtle caption during launch (optional)
                Text("Opening...")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.bottom, 48)
            }
            .padding()
        }
        .onAppear {
            // Fade+pop-in (slow motion feel)
            withAnimation(.easeOut(duration: 1.6)) {
                opacity = 1
                scale = 1.18
                rotation = 0
                blur = 0
            }

            // slight settle after pop
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                withAnimation(.interpolatingSpring(stiffness: 70, damping: 12).speed(0.7)) {
                    scale = 1.0
                    rotation = -2
                }
            }

            // final fade-out and transition to app content
            DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration) {
                withAnimation(.easeInOut(duration: 0.6)) {
                    opacity = 0
                    scale = 0.6
                    textOffset = -24
                }

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    onFinished?()
                }
            }
        }
    }
}

struct LaunchAnimationView_Previews: PreviewProvider {
    static var previews: some View {
        LaunchAnimationView(onFinished: {})
            .previewDisplayName("Launch Animation")
    }
}
