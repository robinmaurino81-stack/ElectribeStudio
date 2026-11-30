import Foundation
import AVFoundation

/// Lightweight playable engine scaffold. Synth voices are rendered into PCM buffers;
/// imported WAV/AIFF files are scheduled directly by AVAudioPlayerNode.
final class AudioEngineController {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let delay = AVAudioUnitDelay()
    private let reverb = AVAudioUnitReverb()
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2)!

    init() {
        engine.attach(player)
        engine.attach(delay)
        engine.attach(reverb)
        delay.delayTime = 0.28
        delay.feedback = 22
        delay.wetDryMix = 12
        reverb.loadFactoryPreset(.mediumHall)
        reverb.wetDryMix = 10
        engine.connect(player, to: delay, format: format)
        engine.connect(delay, to: reverb, format: format)
        engine.connect(reverb, to: engine.mainMixerNode, format: format)
    }

    func start() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            if !engine.isRunning { try engine.start() }
            if !player.isPlaying { player.play() }
        } catch { print("Audio engine start error: \(error)") }
    }

    func stopAll() { player.stop(); player.play() }

    func trigger(part: Part, mode: MachineMode) {
        start()
        if mode == .sampler, let url = part.sampleURL {
            playFile(url, level: part.level)
        } else {
            let frequency: Double
            if part.id == 0 { frequency = 55 }
            else if part.id == 1 { frequency = 180 }
            else if part.id == 3 || part.id == 4 { frequency = 6500 }
            else { frequency = 110 * pow(2.0, Double(part.id % 12) / 12.0 + Double(part.pitch) / 12.0) }
            playTone(frequency: frequency, duration: part.id < 8 ? 0.12 : 0.28,
                     amplitude: Double(part.level), noise: part.id == 1 || part.id == 2 || part.id == 3)
        }
    }

    private func playFile(_ url: URL, level: Float) {
        do {
            let file = try AVAudioFile(forReading: url)
            guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                                frameCapacity: AVAudioFrameCount(file.length)) else { return }
            try file.read(into: buffer)
            player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        } catch { print("Sample read error: \(error)") }
    }

    private func playTone(frequency: Double, duration: Double, amplitude: Double, noise: Bool) {
        let frames = AVAudioFrameCount(44100 * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let left = buffer.floatChannelData?[0],
              let right = buffer.floatChannelData?[1] else { return }
        buffer.frameLength = frames
        let count = Int(frames)
        for i in 0..<count {
            let t = Double(i) / 44100
            let env = min(1.0, Double(i) / 220.0) * exp(-t * (noise ? 22 : 7))
            let fundamental = sin(2 * Double.pi * frequency * t)
            let n = Double.random(in: -1...1)
            let sample = Float((noise ? n * 0.35 + fundamental * 0.25 : fundamental) * env * amplitude * 0.35)
            left[i] = sample; right[i] = sample
        }
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }
}
