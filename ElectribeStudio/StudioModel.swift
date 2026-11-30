import SwiftUI
import AVFoundation
import UniformTypeIdentifiers

@MainActor
final class StudioModel: ObservableObject {
    @Published var mode: MachineMode = .sampler\n    @Published var skin: HardwareSkin = .red
    @Published var pattern = Pattern()
    @Published var selectedPart = 0
    @Published var currentStep = -1
    @Published var isPlaying = false
    @Published var showImporter = false
    @Published var status = "READY"
    let audio = AudioEngineController()
    private var timer: Timer?

    init() { audio.start() }

    func toggleStep(part: Int, step: Int) {
        pattern.parts[part].steps[step].toggle()
    }

    func togglePlay() {
        isPlaying ? stop() : play()
    }

    func play() {
        guard !isPlaying else { return }
        isPlaying = true
        status = "PLAYING"
        currentStep = -1
        let interval = 60.0 / pattern.bpm / 4.0
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.advanceStep() }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        isPlaying = false
        currentStep = -1
        status = "STOPPED"
        audio.stopAll()
    }

    private func advanceStep() {
        currentStep = (currentStep + 1) % 16
        for part in pattern.parts where part.steps[currentStep] {
            audio.trigger(part: part, mode: mode)
        }
    }

    func triggerPad(_ index: Int) {
        selectedPart = index
        audio.trigger(part: pattern.parts[index], mode: mode)
    }

    func importSample(_ url: URL) {
        guard selectedPart >= 0 && selectedPart < 16 else { return }
        pattern.parts[selectedPart].sampleURL = url
        pattern.parts[selectedPart].name = url.deletingPathExtension().lastPathComponent.uppercased()
        status = "SAMPLE LOADED"
    }

    func savePattern() {
        do {
            let payload = PatternDocument(pattern: pattern)
            let data = try JSONEncoder().encode(payload)
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Pattern-\(Int(Date().timeIntervalSince1970)).json")
            try data.write(to: url)
            status = "SAVED: \(url.lastPathComponent)"
        } catch { status = "SAVE ERROR" }
    }
}

private struct PatternDocument: Codable {
    struct PartData: Codable {
        var name: String; var level: Float; var pitch: Float
        var cutoff: Float; var resonance: Float; var steps: [Bool]
    }
    var bpm: Double; var swing: Double; var parts: [PartData]
    init(pattern: Pattern) {
        bpm = pattern.bpm; swing = pattern.swing
        parts = pattern.parts.map { PartData(name: $0.name, level: $0.level, pitch: $0.pitch, cutoff: $0.cutoff, resonance: $0.resonance, steps: $0.steps) }
    }
}
