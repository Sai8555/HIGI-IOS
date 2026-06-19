//
//  XperimentApp.swift
//  Xperiment
//
//  Created by Janapareddy on 17/06/26.
//

import SwiftUI

@main
struct XperimentApp: App {
    @State private var showingLaunch = true
    @ObservedObject private var themeManager = ThemeManager.shared
    
    var body: some Scene {
        WindowGroup {
            Group {
                if showingLaunch {
                    LaunchAnimationView {
                        // when animation finishes, show the main content
                        showingLaunch = false
                        BatteryAlarmManager.shared.start()
                    }
                } else {
                    ContentView()
                }
            }
            .preferredColorScheme(themeManager.currentTheme.colorScheme)
        }
    }
}
