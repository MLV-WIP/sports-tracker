import Foundation
import SwiftUI

@MainActor
class LogoCacheService: ObservableObject {
    static let shared = LogoCacheService()

    private let session = URLSession.shared
    private let cacheDirectory: URL
    private var cache: [String: UIImage] = [:]

    private init() {
        // Create cache directory in documents folder
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        cacheDirectory = documentsPath.appendingPathComponent("TeamLogos")

        // Create directory if it doesn't exist
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)

        // Load cached images into memory
        loadCachedImages()
    }

    // MARK: - Public Interface

    func getCachedLogo(for teamId: String) -> UIImage? {
        return cache[teamId]
    }

    func preloadLogos(for homeTeam: Team, awayTeam: Team) async {
        print("🖼️ Preloading logos for \(homeTeam.abbreviation) vs \(awayTeam.abbreviation)")

        await withTaskGroup(of: Void.self) { group in
            // Download home team logo
            if let logoURL = homeTeam.logoURL {
                group.addTask {
                    await self.downloadAndCacheLogo(url: logoURL, teamId: homeTeam.id)
                }
            }

            // Download away team logo
            if let logoURL = awayTeam.logoURL {
                group.addTask {
                    await self.downloadAndCacheLogo(url: logoURL, teamId: awayTeam.id)
                }
            }
        }
    }

    func clearOldLogos(keepingTeamIds: Set<String>) {
        print("🧹 Clearing old logos, keeping: \(keepingTeamIds)")

        // Remove from memory cache
        cache = cache.filter { keepingTeamIds.contains($0.key) }

        // Remove from disk cache
        guard let fileURLs = try? FileManager.default.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil) else {
            return
        }

        for fileURL in fileURLs {
            let filename = fileURL.lastPathComponent
            let teamId = String(filename.dropLast(4)) // Remove .png extension

            if !keepingTeamIds.contains(teamId) {
                try? FileManager.default.removeItem(at: fileURL)
                print("🗑️ Removed cached logo for team: \(teamId)")
            }
        }
    }

    // MARK: - Private Implementation

    private func downloadAndCacheLogo(url: String, teamId: String) async {
        guard let logoURL = URL(string: url) else {
            print("Invalid logo URL: \(url)")
            return
        }

        // Check if already cached
        if cache[teamId] != nil {
            print("Logo already cached for team: \(teamId)")
            return
        }

        // Check disk cache first
        let cacheFileURL = cacheDirectory.appendingPathComponent("\(teamId).png")
        if let cachedData = try? Data(contentsOf: cacheFileURL),
           let cachedImage = UIImage(data: cachedData) {
            cache[teamId] = cachedImage
            print("✅ Loaded logo from disk cache for team: \(teamId)")
            return
        }

        // Download from network
        do {
            print("📥 Downloading logo for team: \(teamId) from \(url)")
            let (data, response) = try await session.data(from: logoURL)

            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                print("Failed to download logo - HTTP error for team: \(teamId)")
                return
            }

            guard let image = UIImage(data: data) else {
                print("Failed to create image from data for team: \(teamId)")
                return
            }

            // Resize image for optimal performance
            let resizedImage = resizeImage(image, targetSize: CGSize(width: 64, height: 64))

            // Cache in memory
            cache[teamId] = resizedImage

            // Cache to disk
            if let pngData = resizedImage.pngData() {
                try? pngData.write(to: cacheFileURL)
            }

            print("✅ Successfully cached logo for team: \(teamId)")

        } catch {
            print("Failed to download logo for team \(teamId): \(error)")
        }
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
                print("📂 Loaded cached logo for team: \(teamId)")
            }
        }

        print("📂 Loaded \(cache.count) cached logos on startup")
    }

    private func resizeImage(_ image: UIImage, targetSize: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}

// MARK: - SwiftUI AsyncImage Alternative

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