import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Design Color System

struct DesignColors {
    // Primary Colors
    static let primary = Color(red: 0.0, green: 0.48, blue: 1.0) // iOS Blue
    static let secondary = Color(red: 1.0, green: 0.58, blue: 0.0) // Orange
    static let accent = Color(red: 1.0, green: 0.27, blue: 0.23) // Red
    
    // Status Colors
    static let success = Color(red: 0.34, green: 0.85, blue: 0.39) // Green
    static let warning = Color(red: 1.0, green: 0.84, blue: 0.0) // Yellow
    static let error = Color(red: 1.0, green: 0.23, blue: 0.19) // Red
    static let info = Color(red: 0.0, green: 0.48, blue: 1.0) // Blue
    
    // Semantic Colors
    static let excellent = Color(red: 0.34, green: 0.85, blue: 0.39)
    static let good = Color(red: 0.52, green: 0.81, blue: 0.92)
    static let fair = Color(red: 1.0, green: 0.84, blue: 0.0)
    static let poor = Color(red: 1.0, green: 0.23, blue: 0.19)
    
    // Background Colors
    static let backgroundLight = Color(red: 0.98, green: 0.98, blue: 0.98)
    static let backgroundDark = Color(red: 0.11, green: 0.11, blue: 0.12)
    
    // Glass Colors
    static let glassLight = Color.white.opacity(0.7)
    static let glassDark = Color(red: 0.15, green: 0.15, blue: 0.16).opacity(0.7)
    
    // Text Colors
    static let textPrimary = Color(red: 0.0, green: 0.0, blue: 0.0)
    static let textSecondary = Color(red: 0.60, green: 0.60, blue: 0.60)
    static let textTertiary = Color(red: 0.75, green: 0.75, blue: 0.75)
    static let textInverse = Color.white
}

// MARK: - Dynamic Colors (Light/Dark mode aware)

struct DynamicColors {
    static var background: Color {
        #if canImport(UIKit)
        return Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(DesignColors.backgroundDark)
                : UIColor(DesignColors.backgroundLight)
        })
        #else
        return DesignColors.backgroundLight
        #endif
    }
    
    static var surface: Color {
        #if canImport(UIKit)
        return Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1.0)
                : UIColor(red: 0.95, green: 0.95, blue: 0.96, alpha: 1.0)
        })
        #else
        return Color(red: 0.95, green: 0.95, blue: 0.96)
        #endif
    }
    
    static var glass: Color {
        #if canImport(UIKit)
        return Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(DesignColors.glassDark)
                : UIColor(DesignColors.glassLight)
        })
        #else
        return DesignColors.glassLight
        #endif
    }
    
    static var textPrimary: Color {
        #if canImport(UIKit)
        return Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor.white
                : UIColor.black
        })
        #else
        return Color.black
        #endif
    }
    
    static var textSecondary: Color {
        #if canImport(UIKit)
        return Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1.0)
                : UIColor(red: 0.60, green: 0.60, blue: 0.60, alpha: 1.0)
        })
        #else
        return Color(red: 0.60, green: 0.60, blue: 0.60)
        #endif
    }
}

extension Color {
    static var appBackground: Color {
        #if canImport(UIKit)
        return Color(uiColor: .systemBackground)
        #elseif canImport(AppKit)
        return Color(nsColor: .windowBackgroundColor)
        #else
        return Color.clear
        #endif
    }
    
    static var appSecondaryBackground: Color {
        #if canImport(UIKit)
        return Color(uiColor: .secondarySystemBackground)
        #elseif canImport(AppKit)
        return Color(nsColor: .controlBackgroundColor)
        #else
        return Color.clear
        #endif
    }
}

// MARK: - Typography System

struct Typography {
    // Large Title: 34pt, Semi-bold
    static let largeTitle = Font.system(size: 34, weight: .semibold, design: .default)
    
    // Title 1: 28pt, Bold
    static let title1 = Font.system(size: 28, weight: .bold, design: .default)
    
    // Title 2: 22pt, Bold
    static let title2 = Font.system(size: 22, weight: .bold, design: .default)
    
    // Title 3: 20pt, Semibold
    static let title3 = Font.system(size: 20, weight: .semibold, design: .default)
    
    // Headline: 17pt, Semibold
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)
    
    // Body: 17pt, Regular
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    
    // Callout: 16pt, Regular
    static let callout = Font.system(size: 16, weight: .regular, design: .default)
    
    // Subheadline: 15pt, Regular
    static let subheadline = Font.system(size: 15, weight: .regular, design: .default)
    
    // Caption 1: 13pt, Regular
    static let caption1 = Font.system(size: 13, weight: .regular, design: .default)
    
    // Caption 2: 12pt, Regular
    static let caption2 = Font.system(size: 12, weight: .regular, design: .default)
    
    // Small Caption: 11pt, Regular (Custom)
    static let smallCaption = Font.system(size: 11, weight: .regular, design: .default)
}

// MARK: - Spacing System

struct Spacing {
    static let none: CGFloat = 0
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
    static let huge: CGFloat = 48
}

// MARK: - Corner Radius System

struct CornerRadius {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let round: CGFloat = 999
}

// MARK: - Shadow System

struct Shadows {
    // Elevation shadows for depth
    static let none = Shadow(color: .clear, radius: 0, x: 0, y: 0)
    
    static let elevation1 = Shadow(
        color: Color.black.opacity(0.05),
        radius: 2,
        x: 0,
        y: 1
    )
    
    static let elevation2 = Shadow(
        color: Color.black.opacity(0.08),
        radius: 4,
        x: 0,
        y: 2
    )
    
    static let elevation3 = Shadow(
        color: Color.black.opacity(0.12),
        radius: 8,
        x: 0,
        y: 4
    )
    
    static let elevation4 = Shadow(
        color: Color.black.opacity(0.16),
        radius: 16,
        x: 0,
        y: 8
    )
    
    struct Shadow {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - Gradient System

struct GradientSystem {
    // Background gradients
    static let primaryGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.0, green: 0.48, blue: 1.0),
            Color(red: 0.0, green: 0.30, blue: 0.70)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let successGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 0.34, green: 0.85, blue: 0.39),
            Color(red: 0.20, green: 0.60, blue: 0.25)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let warningGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 1.0, green: 0.84, blue: 0.0),
            Color(red: 1.0, green: 0.60, blue: 0.0)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let errorGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color(red: 1.0, green: 0.23, blue: 0.19),
            Color(red: 0.80, green: 0.10, blue: 0.0)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Glass morphism gradient
    static let glassGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color.white.opacity(0.25),
            Color.white.opacity(0.10)
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Animation Presets

struct AnimationPresets {
    static let fast = Animation.easeInOut(duration: 0.2)
    static let normal = Animation.easeInOut(duration: 0.3)
    static let slow = Animation.easeInOut(duration: 0.5)
    
    static let springDefault = Animation.spring(response: 0.3, dampingFraction: 0.7)
    static let springBouncy = Animation.spring(response: 0.4, dampingFraction: 0.6)
    
    static let enterFromBottom = Animation.spring(response: 0.4, dampingFraction: 0.8)
}

// MARK: - Icons

struct IconSystem {
    // Battery Icons
    static let batteryFull = "battery.100"
    static let batteryHigh = "battery.75"
    static let batteryMedium = "battery.50"
    static let batteryLow = "battery.25"
    static let batteryEmpty = "battery.0"
    
    // Performance Icons
    static let cpu = "cpu"
    static let memory = "memorychip"
    
    // Storage Icons
    static let storage = "externaldrive.fill"
    static let trash = "trash.fill"
    
    // Chart Icons
    static let chart = "chart.line.uptrend.xyaxis"
    static let graph = "chart.bar"
    
    // Navigation Icons
    static let home = "house.fill"
    static let settings = "gearshape.fill"
    static let devices = "iphone"
}

// MARK: - Design Tokens Struct

struct DesignTokens {
    static let colors = DesignColors()
    static let typography = Typography()
    static let spacing = Spacing()
    static let cornerRadius = CornerRadius()
    static let shadows = Shadows()
    static let gradients = GradientSystem()
    static let animations = AnimationPresets()
    static let icons = IconSystem()
    
    // MARK: - System Colors
    static let systemBackground = DynamicColors.background
    static let systemForeground = DynamicColors.textPrimary
}
