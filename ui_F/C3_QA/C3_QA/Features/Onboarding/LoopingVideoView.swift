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

    func makeUIView(context: Context) -> PlayerUIView {
        let view = PlayerUIView()

        guard let url = Bundle.main.url(
            forResource: videoName,
            withExtension: videoExtension
        ) else {
            return view
        }

        view.configure(url: url)
        return view
    }

    func updateUIView(_ uiView: PlayerUIView, context: Context) {
        // 필요하면 여기서 재생 상태 업데이트 가능
    }
}

final class PlayerUIView: UIView {
    private var player: AVQueuePlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerLooper: AVPlayerLooper?

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    func configure(url: URL) {
        // .ambient + .mixWithOthers lets background music keep playing
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true, options: [])
        } catch {
            // Silently ignore — fallback to default behavior
        }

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

        queuePlayer.play()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = bounds
    }
}
