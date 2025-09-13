import Foundation
import SwiftUI

// Simplified logo cache for widget extension
class LogoCacheService: ObservableObject {
    static let shared = LogoCacheService()

    private var cache: [String: UIImage] = [:]
    private let cacheDirectory: URL

    private init() {
        // Create cache directory in app group container
        let fileManager = FileManager.default
        let sharedContainer = fileManager.containerURL(forSecurityApplicationGroupIdentifier: "group.com.mlv-sportsTracker.SportsTracker")
        cacheDirectory = (sharedContainer ?? fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0])
            .appendingPathComponent("TeamLogos")

        // Create directory if it doesn't exist
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)

        // Load cached images into memory
        loadCachedImages()
    }

    func getCachedLogo(for teamId: String) -> UIImage? {
        return cache[teamId]
    }

    private func loadCachedImages() {
        guard let fileURLs = try? FileManager.default.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil) else {
            return
        }

        for fileURL in fileURLs where fileURL.pathExtension == "png" {
            let teamId = fileURL.deletingPathExtension().lastPathComponent

            if let data = try? Data(contentsOf: fileURL),
               let image = UIImage(data: data) {
                cache[teamId] = image
            }
        }
    }
}

// SwiftUI View for displaying cached logos
struct CachedAsyncImage: View {
    let teamId: String
    let size: CGFloat

    @StateObject private var logoCache = LogoCacheService.shared

    var body: some View {
        Group {
            if let cachedImage = logoCache.getCachedLogo(for: teamId) {
                Image(uiImage: cachedImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .onAppear {
                        print("📱 Displaying cached logo for team: \(teamId)")
                    }
            } else {
                // Don't show fallback text - just omit the logo entirely
                EmptyView()
                    .onAppear {
                        print("📱 No logo found for team: \(teamId), omitting logo display")
                    }
            }
        }
        .frame(width: size, height: size)
    }
}

