import SwiftUI
import Foundation

// Simple app icon generator for Sports Tracker
// Run with: swift create_app_icon.swift

struct AppIconView: View {
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.blue, Color.green],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Sports icon
            Image(systemName: "sportscourt.fill")
                .font(.system(size: 300, weight: .bold))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
        }
        .frame(width: 1024, height: 1024)
    }
}

// This would need to be run in a SwiftUI app context to generate
print("To create app icon:")
print("1. Use SF Symbols app to export 'sportscourt.fill' as PNG")
print("2. Or use Canva/Figma to create a 1024x1024 sports icon")
print("3. Use AppIcon.co to generate all sizes")
print("4. Drag into Xcode Assets.xcassets → AppIcon")