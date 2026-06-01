import SwiftUI
import AVKit
import AVFoundation

struct PlayerView: View {
    let playUrl: PlayUrl
    @State private var player: AVPlayer?
    @State private var playerViewController: AVPlayerViewController?
    
    var body: some View {
        VideoPlayerRepresentable(url: URL(string: playUrl.url))
            .edgesIgnoringSafeArea(.all)
            .onAppear {
                if let url = URL(string: playUrl.url) {
                    player = AVPlayer(url: url)
                }
            }
    }
}

struct VideoPlayerRepresentable: UIViewControllerRepresentable {
    let url: URL?
    
    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let playerVC = AVPlayerViewController()
        if let url = url {
            let player = AVPlayer(url: url)
            playerVC.player = player
            player.play()
        }
        return playerVC
    }
    
    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        
    }
}

#Preview {
    PlayerView(playUrl: PlayUrl(url: "https://example.com/video.mp4", type: "MP4"))
}
