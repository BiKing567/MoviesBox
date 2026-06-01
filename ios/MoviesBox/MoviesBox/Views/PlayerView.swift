import SwiftUI
import AVKit
import AVFoundation

struct PlayerView: View {
    let playUrl: PlayUrl
    @State private var player: AVPlayer?
    
    var body: some View {
        VideoPlayerRepresentable(url: URL(string: playUrl.url))
            .frame(minWidth: 800, minHeight: 600)
            .onAppear {
                if let url = URL(string: playUrl.url) {
                    player = AVPlayer(url: url)
                }
            }
    }
}

struct VideoPlayerRepresentable: NSViewRepresentable {
    let url: URL?
    
    func makeNSView(context: Context) -> AVPlayerView {
        let playerView = AVPlayerView()
        playerView.controlsStyle = .automatic
        playerView.showsFullScreenToggleButton = true
        
        if let url = url {
            let player = AVPlayer(url: url)
            playerView.player = player
            player.play()
        }
        
        return playerView
    }
    
    func updateNSView(_ nsView: AVPlayerView, context: Context) {
    }
}

#Preview {
    PlayerView(playUrl: PlayUrl(url: "https://example.com/video.mp4", type: "MP4"))
}
