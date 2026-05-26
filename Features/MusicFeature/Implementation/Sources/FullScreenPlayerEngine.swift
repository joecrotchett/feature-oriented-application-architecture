import CloudStorageCapabilityInterface
import Foundation
import MusicFeatureInterface
import Observation
import TelemetryCapabilityInterface

/// Manages favorites and sleep timer for the fullscreen player.
/// Delegates playback to the shared MusicEngine.
@Observable
@MainActor
final class FullScreenPlayerEngine {
    // MARK: - Favorite State

    var isFavorite = false
    var isSavingFavorite = false
    var activeHearts: [HeartParticle] = []
    var favoriteErrorMessage: String?
    var favoriteSignInMessage: String?
    var favoriteAlertMessage: String?

    var canFavorite: Bool {
        userId != nil
    }

    // MARK: - Retained Metadata (persists after stop for display)

    var lastSongTitle: String?
    var lastArtistName: String?
    var lastAlbumArtURL: URL?

    // MARK: - Sleep Timer State

    var activeSleepTimer: SleepTimerDuration?
    var isTimerSheetPresented = false

    // MARK: - Dependencies

    let musicEngine: MusicEngine
    private let favoriteSongRepository: any FavoriteSongRepository
    private let appLogger: any AppLogger
    private let errorReporter: any ErrorReporter
    private let userId: String?
    private var sleepTimerTask: Task<Void, Never>?

    init(
        musicEngine: MusicEngine,
        favoriteSongRepository: any FavoriteSongRepository,
        appLogger: any AppLogger,
        errorReporter: any ErrorReporter,
        userId: String?,
    ) {
        self.musicEngine = musicEngine
        self.favoriteSongRepository = favoriteSongRepository
        self.appLogger = appLogger
        self.errorReporter = errorReporter
        self.userId = userId
    }

    // MARK: - Favorites

    /// Checks if the current song is in the user's favorites. Silent on failure.
    func checkIfFavorite() async {
        guard let userId, let songTitle = musicEngine.songTitle, let artistName = musicEngine.artistName else {
            isFavorite = false
            return
        }
        do {
            isFavorite = try await favoriteSongRepository.isFavorite(
                songTitle: songTitle,
                artistName: artistName,
                userId: userId,
            )
        } catch {
            appLogger.warn("Favorite check failed", attributes: ["error": error.localizedDescription])
            isFavorite = false
        }
    }

    /// Toggles favorite state with optimistic UI. Reverts on failure.
    func toggleFavorite() async {
        // Anonymous users can't favorite
        guard let userId else {
            favoriteAlertMessage = String(localized: "Sign in to save favorites.", bundle: .module)
            return
        }

        guard let songTitle = musicEngine.songTitle, let artistName = musicEngine.artistName else {
            return
        }

        let wasAlreadyFavorite = isFavorite

        // Optimistic UI toggle
        isFavorite.toggle()
        isSavingFavorite = true
        favoriteErrorMessage = nil

        // Spawn heart particles when favoriting
        if isFavorite {
            let newParticles = (0 ..< 5).map { _ in HeartParticle() }
            activeHearts.append(contentsOf: newParticles)
            cleanupHearts(newParticles)
        }

        appLogger.info("Favorite toggled", attributes: ["song": songTitle, "isFavorite": "\(isFavorite)"])

        do {
            if isFavorite {
                let song = FavoriteSong(
                    songTitle: songTitle,
                    artistName: artistName,
                    albumArtURL: musicEngine.albumArtURL?.absoluteString,
                )
                try await favoriteSongRepository.addFavorite(song, userId: userId)
            } else {
                try await favoriteSongRepository.removeFavorite(
                    songTitle: songTitle,
                    artistName: artistName,
                    userId: userId,
                )
            }
        } catch {
            // Rollback on failure
            isFavorite = wasAlreadyFavorite
            favoriteAlertMessage = userMessage(for: error)

            // Only report unexpected errors
            if let cloudError = error as? CloudStorageError {
                switch cloudError {
                case .networkError:
                    appLogger.warn("Favorite save failed (network)", attributes: ["error": error.localizedDescription])
                default:
                    errorReporter.capture(error: error)
                }
            } else {
                errorReporter.capture(error: error)
            }
        }

        isSavingFavorite = false
    }

    // MARK: - Sleep Timer

    func setSleepTimer(_ duration: SleepTimerDuration) {
        cancelSleepTimer()
        activeSleepTimer = duration
        appLogger.info("Sleep timer set", attributes: ["duration": duration.displayName])

        sleepTimerTask = Task {
            try? await Task.sleep(for: duration.duration)
            guard !Task.isCancelled else { return }
            appLogger.info("Sleep timer expired, stopping playback")
            musicEngine.stop()
            activeSleepTimer = nil
        }
    }

    func cancelSleepTimer() {
        if activeSleepTimer != nil {
            appLogger.info("Sleep timer cancelled")
        }
        sleepTimerTask?.cancel()
        sleepTimerTask = nil
        activeSleepTimer = nil
    }

    // MARK: - Error Mapping

    private func userMessage(for error: any Error) -> String {
        guard let cloudError = error as? CloudStorageError else {
            return String(localized: "Something went wrong. Please try again.", bundle: .module)
        }
        return switch cloudError {
        case .networkError:
            String(localized: "Connection problem. Check your internet and try again.", bundle: .module)
        case .permissionDenied:
            String(localized: "You don't have permission to save favorites.", bundle: .module)
        case .unavailable:
            String(localized: "Service temporarily unavailable. Try again in a moment.", bundle: .module)
        case .documentNotFound, .encodingFailed, .decodingFailed, .quotaExceeded, .unknown:
            String(localized: "Couldn't save favorite. Please try again.", bundle: .module)
        }
    }

    // MARK: - Private

    /// Clears transient messages after a delay.
    private func clearTransientMessage() {
        Task {
            try? await Task.sleep(for: .seconds(3))
            favoriteErrorMessage = nil
            favoriteSignInMessage = nil
        }
    }

    /// Removes heart particles after animation completes.
    private func cleanupHearts(_ particles: [HeartParticle]) {
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            activeHearts.removeAll { particle in
                particles.contains { $0.id == particle.id }
            }
        }
    }

    /// Snapshots the current song metadata so it persists visually after stop.
    /// Called from .onChange(of: musicEngine.songTitle) in the view.
    func retainCurrentMetadata() {
        if let title = musicEngine.songTitle {
            lastSongTitle = title
        }
        if let artist = musicEngine.artistName {
            lastArtistName = artist
        }
        if let art = musicEngine.albumArtURL {
            lastAlbumArtURL = art
        }
    }

    /// Call when the fullscreen player is dismissed to clean up running tasks.
    func tearDown() {
        cancelSleepTimer()
    }
}
