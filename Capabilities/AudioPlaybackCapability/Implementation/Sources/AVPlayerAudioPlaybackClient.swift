@_exported import AudioPlaybackCapabilityInterface
import AVFoundation
import Foundation
import MediaPlayer
import os.log
import UIKit

private let logger = Logger(subsystem: "AudioPlaybackCapability", category: "AVPlayer")

/// Concrete `AudioPlaybackClient` implementation backed by AVPlayer.
///
/// Wraps AVPlayer for HLS audio streaming. Uses KVO to observe player state
/// and translates it into `AudioPlaybackState` values emitted via `AsyncStream`.
/// Integrates with MPNowPlayingInfoCenter for lock screen metadata and
/// MPRemoteCommandCenter for lock screen play/pause controls.
///
/// Marked `@unchecked Sendable` because AVPlayer is not Sendable but we
/// guarantee thread safety by performing all AVPlayer operations on the main actor.
@MainActor
public final class AVPlayerAudioPlaybackClient: AudioPlaybackClient, @unchecked Sendable {
    private var player: AVPlayer?
    private var statusObservation: NSKeyValueObservation?
    private var timeControlObservation: NSKeyValueObservation?
    private var errorObservation: NSObjectProtocol?
    private var interruptionObserver: NSObjectProtocol?
    private var routeChangeObserver: NSObjectProtocol?
    private var continuation: AsyncStream<AudioPlaybackState>.Continuation?
    private var currentState: AudioPlaybackState = .idle
    private var remoteCommandsConfigured = false
    /// Stored Now Playing dictionary — mutated in-place and reassigned to
    /// MPNowPlayingInfoCenter to avoid race conditions per Apple guidance.
    private var nowPlayingInfo: [String: Any] = [:]

    public init() {
        configureAudioSession()
        observeAudioSessionInterruptions()
        observeRouteChanges()
    }

    // MARK: - Audio Session

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)
            logger.info("Audio session configured: category=playback")
        } catch {
            logger.error("Audio session configuration failed: \(error.localizedDescription)")
        }
    }

    // MARK: - AudioPlaybackClient

    public var stateChanges: AsyncStream<AudioPlaybackState> {
        let (stream, continuation) = AsyncStream<AudioPlaybackState>.makeStream()
        self.continuation = continuation
        continuation.yield(currentState)
        return stream
    }

    /// Yields a state change and tracks it so new stream consumers get the current state.
    private func emitState(_ state: AudioPlaybackState) {
        currentState = state
        continuation?.yield(state)
    }

    public func play(url: URL) async {
        logger.info("play(url:) called — \(url.host() ?? "unknown", privacy: .public)")
        tearDownObservations()

        emitState(.loading)

        let playerItem = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: playerItem)
        player = newPlayer

        setupObservations(for: newPlayer, item: playerItem)
        newPlayer.play()
        configureRemoteCommandCenter()
        logger.info("AVPlayer.play() invoked, waiting for KVO callbacks")
    }

    public func pause() {
        logger.debug("pause() called")
        player?.pause()
    }

    public func resume() {
        logger.debug("resume() called")
        player?.play()
    }

    public func stop() {
        logger.debug("stop() called")
        tearDownObservations()
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        clearNowPlayingInfo()
        emitState(.idle)
    }

    // MARK: - Now Playing Info Center

    public func updateNowPlayingInfo(_ metadata: NowPlayingMetadata) async {
        nowPlayingInfo[MPMediaItemPropertyTitle] = metadata.title
        nowPlayingInfo[MPMediaItemPropertyArtist] = metadata.artist
        nowPlayingInfo[MPNowPlayingInfoPropertyIsLiveStream] = metadata.isLiveStream
        nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = 1.0
        nowPlayingInfo[MPNowPlayingInfoPropertyElapsedPlaybackTime] = 0.0

        if let artworkURL = metadata.artworkURL {
            if let image = await downloadImage(url: artworkURL) {
                let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
                nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
            }
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
        logger.info("Now Playing info updated: \(metadata.title) by \(metadata.artist)")
    }

    public func clearNowPlayingInfo() {
        nowPlayingInfo = [:]
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        logger.info("Now Playing info cleared")
    }

    /// Updates the playback rate in the stored Now Playing dictionary when
    /// timeControlStatus changes. This is critical for iOS to show/hide the
    /// Now Playing widget and keep the lock screen controls in sync.
    private func updateNowPlayingPlaybackState(rate: Double) {
        guard !nowPlayingInfo.isEmpty else { return }
        nowPlayingInfo[MPNowPlayingInfoPropertyPlaybackRate] = rate
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
    }

    // MARK: - Remote Command Center

    private func configureRemoteCommandCenter() {
        guard !remoteCommandsConfigured else { return }
        remoteCommandsConfigured = true

        let commandCenter = MPRemoteCommandCenter.shared()

        commandCenter.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                self?.player?.play()
            }
            return .success
        }

        commandCenter.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                self?.player?.pause()
            }
            return .success
        }

        commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                guard let self, let player = self.player else { return }
                if player.timeControlStatus == .playing {
                    player.pause()
                } else {
                    player.play()
                }
            }
            return .success
        }

        // Disable skip/next/previous — not applicable for live radio
        commandCenter.skipForwardCommand.isEnabled = false
        commandCenter.skipBackwardCommand.isEnabled = false
        commandCenter.nextTrackCommand.isEnabled = false
        commandCenter.previousTrackCommand.isEnabled = false

        logger.info("Remote command center configured")
    }

    // MARK: - Audio Session Interruption Handling

    private func observeAudioSessionInterruptions() {
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main,
        ) { [weak self] notification in
            Task { @MainActor in
                guard let self else { return }
                guard let typeValue = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                      let type = AVAudioSession.InterruptionType(rawValue: typeValue)
                else { return }

                switch type {
                case .began:
                    logger.info("Audio interruption began")
                // System automatically pauses AVPlayer; KVO will emit .paused
                case .ended:
                    let optionsValue = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                    let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
                    if options.contains(.shouldResume) {
                        logger.info("Audio interruption ended — resuming playback")
                        self.player?.play()
                    } else {
                        logger.info("Audio interruption ended — not resuming (system did not request)")
                    }
                @unknown default:
                    break
                }
            }
        }
    }

    // MARK: - Route Change Handling

    private func observeRouteChanges() {
        routeChangeObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main,
        ) { [weak self] notification in
            Task { @MainActor in
                guard let self else { return }
                guard let reasonValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
                      let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue)
                else { return }

                if reason == .oldDeviceUnavailable {
                    logger.info("Audio route changed — old device unavailable, pausing")
                    self.player?.pause()
                }
            }
        }
    }

    // MARK: - Artwork Download

    @concurrent
    private func downloadImage(url: URL) async -> UIImage? {
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return UIImage(data: data)
        } catch {
            logger.warning("Failed to download artwork: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - KVO Observations

    private func setupObservations(for player: AVPlayer, item: AVPlayerItem) {
        // Observe item status for loading errors
        statusObservation = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            Task { @MainActor in
                guard let self else { return }
                switch item.status {
                case .failed:
                    let message = item.error?.localizedDescription ?? "Unknown playback error"
                    let errorLog = item.errorLog()?.events.map { "[\($0.errorDomain):\($0.errorStatusCode)] \($0.errorComment ?? "no comment")" }.joined(separator: "; ")
                    logger.error("AVPlayerItem.status → failed: \(message)")
                    if let errorLog {
                        logger.error("Error log events: \(errorLog)")
                    }
                    self.emitState(.failed(.playbackFailed(message)))
                case .readyToPlay:
                    logger.info("AVPlayerItem.status → readyToPlay")
                case .unknown:
                    logger.debug("AVPlayerItem.status → unknown")
                @unknown default:
                    break
                }
            }
        }

        // Observe timeControlStatus for play/pause/waiting state and sync Now Playing info
        timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
            Task { @MainActor in
                guard let self else { return }
                switch player.timeControlStatus {
                case .playing:
                    logger.info("timeControlStatus → playing")
                    self.emitState(.playing)
                    self.updateNowPlayingPlaybackState(rate: 1.0)
                case .paused:
                    if player.currentItem != nil {
                        logger.info("timeControlStatus → paused")
                        self.emitState(.paused)
                        self.updateNowPlayingPlaybackState(rate: 0.0)
                    }
                case .waitingToPlayAtSpecifiedRate:
                    let reason = player.reasonForWaitingToPlay?.rawValue ?? "unknown"
                    logger.info("timeControlStatus → waiting (reason: \(reason))")
                    self.emitState(.loading)
                    self.updateNowPlayingPlaybackState(rate: 0.0)
                @unknown default:
                    break
                }
            }
        }

        // Observe AVPlayerItem failure notifications for additional error detail
        errorObservation = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemFailedToPlayToEndTime,
            object: item,
            queue: .main,
        ) { notification in
            if let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error {
                logger.error("AVPlayerItemFailedToPlayToEndTime: \(error.localizedDescription)")
            }
        }
    }

    private func tearDownObservations() {
        statusObservation?.invalidate()
        statusObservation = nil
        timeControlObservation?.invalidate()
        timeControlObservation = nil
        if let errorObservation {
            NotificationCenter.default.removeObserver(errorObservation)
        }
        errorObservation = nil
    }

    deinit {
        // KVO observations (statusObservation, timeControlObservation) are automatically
        // invalidated when the NSKeyValueObservation is deallocated — no manual cleanup needed.
        // NotificationCenter observers registered with addObserver(forName:) using a returned
        // token are also cleaned up on dealloc. Just finish the stream.
        continuation?.finish()
    }
}
