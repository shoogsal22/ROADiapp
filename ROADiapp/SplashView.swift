
import SwiftUI
import AVKit

struct SplashView: View {

    @State private var showLibrary = false

    var body: some View {

        NavigationStack {

            ZStack {

                Color(
                    red: 242.0 / 255.0,
                    green: 242.0 / 255.0,
                    blue: 242.0 / 255.0
                )
                .ignoresSafeArea()

                if showLibrary {

                    HomeView()

                } else {

                    ROADiVideoView {
                        showLibrary = true
                    }
                    .ignoresSafeArea()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - Video Player

struct ROADiVideoView: UIViewRepresentable {

    var onFinished: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinished: onFinished)
    }

    func makeUIView(context: Context) -> UIView {

        let view = ROADiPlayerContainerView()

        view.backgroundColor = UIColor(
            red: 242.0 / 255.0,
            green: 242.0 / 255.0,
            blue: 242.0 / 255.0,
            alpha: 1
        )

        guard let url = Bundle.main.url(
            forResource: "ROADiAnimation",
            withExtension: "mp4"
        ) else {

            DispatchQueue.main.async {
                context.coordinator.onFinished()
            }

            return view
        }

        let player = AVPlayer(url: url)
        let playerLayer = AVPlayerLayer(player: player)

        playerLayer.videoGravity = .resizeAspect
        playerLayer.backgroundColor = UIColor.clear.cgColor

        view.playerLayer = playerLayer
        view.layer.addSublayer(playerLayer)

        context.coordinator.player = player

        context.coordinator.observer =
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: player.currentItem,
                queue: .main
            ) { _ in
                context.coordinator.onFinished()
            }

        player.play()

        return view
    }

    func updateUIView(
        _ uiView: UIView,
        context: Context
    ) {
    }

    static func dismantleUIView(
        _ uiView: UIView,
        coordinator: Coordinator
    ) {

        coordinator.player?.pause()

        if let observer = coordinator.observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    class Coordinator {

        var player: AVPlayer?
        var observer: NSObjectProtocol?

        let onFinished: () -> Void

        init(onFinished: @escaping () -> Void) {
            self.onFinished = onFinished
        }
    }
}

// MARK: - Video Container

final class ROADiPlayerContainerView: UIView {

    var playerLayer: AVPlayerLayer?

    override func layoutSubviews() {
        super.layoutSubviews()
        playerLayer?.frame = bounds
    }
}

#Preview {
    SplashView()
}


