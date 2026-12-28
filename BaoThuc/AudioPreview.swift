import AVFoundation
import Foundation
import Combine

final class AudioPreview: NSObject, ObservableObject, AVAudioPlayerDelegate {
    private var player: AVAudioPlayer?

    func play(fileName: String?) {
        stop()
        guard let fileName, fileName != "default", let url = Bundle.main.url(forResource: fileName, withExtension: nil) else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = 1
            player?.play()
        } catch { player = nil }
    }

    func stop() { player?.stop(); player = nil }
}
