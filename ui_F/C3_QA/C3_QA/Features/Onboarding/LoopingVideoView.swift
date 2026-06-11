//
//  LoopingVideoView.swift
//  onboardingAndHome
//
//  Created by Sunghyun Kim on 5/31/26.
//

import SwiftUI
import AVFoundation

struct LoopingVideoView: UIViewRepresentable {
    let videoName: String
    let videoExtension: String
    var isPlaying: Bool = true

    func makeUIView(context: Context) -> PlayerUIView {
        PlayerUIView()
    }

    func updateUIView(_ uiView: PlayerUIView, context: Context) {
        guard let url = Bundle.main.url(
            forResource: videoName,
            withExtension: videoExtension
        ) else { return }

        if isPlaying {
            uiView.play(url: url)
        } else {
            uiView.pause()
        }
    }

    static func dismantleUIView(_ uiView: PlayerUIView, coordinator: ()) {
        uiView.stop()
    }
}

final class PlayerUIView: UIView {
    private var player: AVQueuePlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerLooper: AVPlayerLooper?
    private var configuredURL: URL?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    func play(url: URL) {
        if configuredURL != url {
            configure(url: url)
        }

        player?.play()
    }

    func pause() {
        player?.pause()
    }

    func stop() {
        player?.pause()
        playerLayer?.removeFromSuperlayer()
        player = nil
        playerLayer = nil
        playerLooper = nil
        configuredURL = nil
    }

    private func configure(url: URL) {
        stop()

        let item = AVPlayerItem(url: url)

        let queuePlayer = AVQueuePlayer()
        queuePlayer.isMuted = true
        queuePlayer.actionAtItemEnd = .none
        queuePlayer.preventsDisplaySleepDuringVideoPlayback = false

        let layer = AVPlayerLayer(player: queuePlayer)
        layer.videoGravity = .resizeAspectFill

        self.layer.addSublayer(layer)

        self.player = queuePlayer
        self.playerLayer = layer
        self.playerLooper = AVPlayerLooper(player: queuePlayer, templateItem: item)
        self.configuredURL = url
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = bounds
    }
}
