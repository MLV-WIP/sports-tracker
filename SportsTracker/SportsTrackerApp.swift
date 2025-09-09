import SwiftUI
import ActivityKit
import WidgetKit

@main
struct SportsTrackerApp: App {
    @StateObject private var gameManager = GameManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(gameManager)
                .onAppear {
                    gameManager.registerBackgroundTasks()
                }
        }
    }
}

