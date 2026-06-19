//
//  ContentView.swift
//  Xperiment
//
//  Created by Janapareddy on 17/06/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            TabView {
                // Dashboard Tab
                DashboardView()
                    .tabItem {
                        Label("Home", systemImage: "house.fill")
                    }
                
                // Battery Tab
                BatteryTabView()
                    .tabItem {
                        Label("Battery", systemImage: "battery.100")
                    }
                
                // Performance Tab
                PerformanceTabView()
                    .tabItem {
                        Label("Performance", systemImage: "cpu")
                    }
                
                // Storage Tab
                StorageTabView()
                    .tabItem {
                        Label("Storage", systemImage: "externaldrive.fill")
                    }
                
                // Settings Tab
                SettingsTabView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
            }
            
            // Draggable Live Performance Overlay HUD
            FloatingPerformanceOverlayView()
        }
    }
}

#Preview {
    ContentView()
}
