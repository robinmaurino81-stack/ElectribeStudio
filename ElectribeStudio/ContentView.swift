import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var studio: StudioModel
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 5), count: 8)

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 0.10, green: 0.11, blue: 0.12).ignoresSafeArea()
                VStack(spacing: 9) {
                    header
                    skinSelector
                    machineSelector
                    HStack(alignment: .top, spacing: 10) {
                        partList
                            .frame(width: geo.size.width * 0.24)
                        VStack(spacing: 9) {
                            stepSequencer
                            controls
                        }
                    }
                    padBank
                    footer
                }
                .padding(.horizontal, 12).padding(.vertical, 8)
            }
        }
        .fileImporter(isPresented: $studio.showImporter, allowedContentTypes: [.wav, .audio], allowsMultipleSelection: false) { result in
            if case .success(let urls) = result, let url = urls.first {
                let access = url.startAccessingSecurityScopedResource()
                studio.importSample(url)
                if access { url.stopAccessingSecurityScopedResource() }
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text("electribe").font(.system(size: 26, weight: .black, design: .rounded)).italic().foregroundStyle(accent)
                Text(studio.skin == .red ? "ELECTRIBE 2 SAMPLER STYLE" : "ELECTRIBE 2 SYNTH STYLE").font(.system(size: 8, weight: .bold)).tracking(1.5)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("PATTERN  A.01").font(.system(size: 11, weight: .bold, design: .monospaced))
                Text(studio.status).font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(.green)
            }
        }.foregroundStyle(Color.white).padding(.horizontal, 4)
    }

    private var accent: Color {
        studio.skin == .red
            ? Color(red: 0.88, green: 0.20, blue: 0.13)
            : Color(red: 0.12, green: 0.48, blue: 0.82)
    }

    private var skinSelector: some View {
        HStack(spacing: 6) {
            Text("HARDWARE").font(.system(size: 8, weight: .black)).foregroundStyle(.gray)
            ForEach(HardwareSkin.allCases) { skin in
                Button { studio.skin = skin } label: {
                    HStack(spacing: 5) {
                        Circle().fill(skin == .red ? Color(red: 0.88, green: 0.20, blue: 0.13) : Color(red: 0.12, green: 0.48, blue: 0.82))
                            .frame(width: 8, height: 8)
                        Text(skin == .red ? "RED SAMPLER" : "BLUE SYNTH")
                            .font(.system(size: 9, weight: .black))
                    }
                    .frame(maxWidth: .infinity).padding(.vertical, 7)
                    .background(studio.skin == skin ? accent.opacity(0.32) : Color(white: 0.17))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(studio.skin == skin ? accent : Color.white.opacity(0.08), lineWidth: 1))
                    .foregroundStyle(.white)
                }
            }
        }
    }

    private var machineSelector: some View {
        HStack(spacing: 0) {
            ForEach(MachineMode.allCases) { mode in
                Button { studio.mode = mode } label: {
                    Text(mode.rawValue).font(.system(size: 12, weight: .black))
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                        .background(studio.mode == mode ? accent : Color(white: 0.18))
                        .foregroundStyle(.white)
                }
            }
        }.clipShape(RoundedRectangle(cornerRadius: 5))
    }

    private var partList: some View {
        VStack(spacing: 4) {
            Text("PART").font(.system(size: 9, weight: .black)).foregroundStyle(.gray)
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(0..<16, id: \.self) { i in
                        Button { studio.selectedPart = i } label: {
                            HStack(spacing: 3) {
                                Text(String(format: "%02d", i + 1)).font(.system(size: 9, weight: .bold, design: .monospaced))
                                Text(studio.pattern.parts[i].name).font(.system(size: 8, weight: .bold)).lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(6).frame(maxWidth: .infinity)
                            .background(studio.selectedPart == i ? accent : Color(white: 0.20))
                            .foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 3))
                        }
                    }
                }
            }
        }
    }

    private var stepSequencer: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("STEP SEQUENCER").font(.system(size: 10, weight: .black)).tracking(1)
                Spacer()
                Text("1 — 16").font(.system(size: 9, design: .monospaced)).foregroundStyle(.gray)
            }.foregroundStyle(.white)
            LazyVGrid(columns: columns, spacing: 7) {
                ForEach(0..<16, id: \.self) { step in
                    Button { studio.toggleStep(part: studio.selectedPart, step: step) } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(stepFill(step))
                            RoundedRectangle(cornerRadius: 3).stroke(Color.white.opacity(0.13), lineWidth: 1)
                            Text("\(step + 1)").font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundStyle(studio.pattern.parts[studio.selectedPart].steps[step] ? .black : .white.opacity(0.7))
                        }.aspectRatio(1, contentMode: .fit)
                    }
                }
            }
            HStack {
                Text("BPM").font(.system(size: 9, weight: .black)).foregroundStyle(.gray)
                Slider(value: $studio.pattern.bpm, in: 60...240, step: 1).tint(.orange)
                Text("\(Int(studio.pattern.bpm))").font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(.white).frame(width: 35)
            }
        }.padding(10).background(Color(white: 0.16)).clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func stepFill(_ step: Int) -> Color {
        if studio.currentStep == step { return .white }
        return studio.pattern.parts[studio.selectedPart].steps[step] ? accent : Color(white: step % 4 == 0 ? 0.31 : 0.24)
    }

    private var controls: some View {
        HStack(spacing: 7) {
            knob("LEVEL", value: $studio.pattern.parts[studio.selectedPart].level)
            knob("PITCH", value: $studio.pattern.parts[studio.selectedPart].pitch, range: -12...12)
            knob("CUTOFF", value: $studio.pattern.parts[studio.selectedPart].cutoff)
            knob("RESO", value: $studio.pattern.parts[studio.selectedPart].resonance)
            if studio.mode == .sampler {
                Button { studio.showImporter = true } label: {
                    VStack(spacing: 5) { Image(systemName: "waveform.badge.plus").font(.title2); Text("LOAD WAV").font(.system(size: 8, weight: .black)) }
                        .foregroundStyle(.white).frame(maxWidth: .infinity).padding(8).background(Color(white: 0.23)).clipShape(RoundedRectangle(cornerRadius: 5))
                }
            }
        }.padding(8).background(Color(white: 0.16)).clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func knob(_ title: String, value: Binding<Float>, range: ClosedRange<Float> = 0...1) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().stroke(Color(white: 0.36), lineWidth: 5)
                Circle().trim(from: 0, to: CGFloat((value.wrappedValue - range.lowerBound) / (range.upperBound - range.lowerBound)))
                    .stroke(accent, style: StrokeStyle(lineWidth: 5, lineCap: .round)).rotationEffect(.degrees(-90))
                Circle().fill(Color(white: 0.22)).padding(5)
                Image(systemName: "circle.fill").font(.system(size: 5)).foregroundStyle(.white).offset(y: -8)
            }.frame(width: 37, height: 37)
                .gesture(DragGesture(minimumDistance: 0).onChanged { g in
                    let delta = Float(-g.translation.height / 120) * (range.upperBound - range.lowerBound)
                    value.wrappedValue = min(range.upperBound, max(range.lowerBound, value.wrappedValue + delta))
                })
            Text(title).font(.system(size: 8, weight: .black)).foregroundStyle(.white)
        }.frame(maxWidth: .infinity)
    }

    private var padBank: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 8), spacing: 5) {
            ForEach(0..<16, id: \.self) { i in
                Button { studio.triggerPad(i) } label: {
                    VStack(spacing: 2) {
                        Text(String(format: "%02d", i + 1)).font(.system(size: 13, weight: .black, design: .monospaced))
                        Text(studio.pattern.parts[i].name).font(.system(size: 7, weight: .bold)).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity).frame(height: 43)
                    .background(studio.selectedPart == i ? accent : Color(white: 0.23))
                    .foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }
        }
    }

    private var footer: some View {
        HStack(spacing: 9) {
            Button { studio.togglePlay() } label: {
                Label(studio.isPlaying ? "STOP" : "PLAY", systemImage: studio.isPlaying ? "stop.fill" : "play.fill")
                    .font(.system(size: 12, weight: .black)).frame(maxWidth: .infinity).padding(10)
                    .background(studio.isPlaying ? Color.gray : Color.green.opacity(0.8)).foregroundStyle(.black).clipShape(RoundedRectangle(cornerRadius: 5))
            }
            Button { studio.savePattern() } label: {
                Label("SAVE", systemImage: "square.and.arrow.down").font(.system(size: 12, weight: .black))
                    .frame(maxWidth: .infinity).padding(10).background(Color(white: 0.25)).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 5))
            }
        }
    }
}
