import Foundation

enum MachineMode: String, CaseIterable, Identifiable {
    case synth = "E2 SYNTH"
    case sampler = "E2 SAMPLER"
    var id: String { rawValue }
}

struct Part: Identifiable {
    let id: Int
    var name: String
    var level: Float = 0.8
    var pitch: Float = 0
    var cutoff: Float = 0.75
    var resonance: Float = 0.15
    var steps: [Bool] = Array(repeating: false, count: 16)
    var sampleURL: URL? = nil
}

struct Pattern {
    var parts: [Part] = (0..<16).map { i in
        Part(id: i, name: ["KICK","SNARE","CLAP","CLOSED HH","OPEN HH","PERC 1","PERC 2","TOM","BASS","LEAD","CHORD","FX","SAMPLE 1","SAMPLE 2","SAMPLE 3","SAMPLE 4"][i])
    }
    var bpm: Double = 120
    var swing: Double = 0
}


enum HardwareSkin: String, CaseIterable, Identifiable {
    case blue = "ELECTRIBE 2"
    case red = "ELECTRIBE 2 SAMPLER"
    var id: String { rawValue }
}
