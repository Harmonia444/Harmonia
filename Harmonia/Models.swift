import SwiftUI
import Foundation

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }

    static let jbPurple = Color(hex: 0x8B5CF6)
    static let jbViolet = Color(hex: 0x6D3BE8)
    static let jbPink   = Color(hex: 0xD946EF)
    static let jbBg     = Color(hex: 0x08070D)
    static let jbCard   = Color(hex: 0x16141E)
    static let jbCard2  = Color(hex: 0x1E1B29)
    static let jbLine   = Color.white.opacity(0.06)
}

enum JBPhase {
    case ready, running, done
}

enum WeatherEffect: String, CaseIterable, Identifiable {
    case none, rain, snow, storm
    var id: String { rawValue }
    var title: String {
        switch self {
        case .none: return "None"
        case .rain: return "Rain"
        case .snow: return "Snow"
        case .storm: return "Storm"
        }
    }
    var symbol: String {
        switch self {
        case .none: return "circle.slash"
        case .rain: return "cloud.rain"
        case .snow: return "cloud.snow"
        case .storm: return "cloud.bolt.rain"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var phase: JBPhase = .ready
    @Published var progress: Double = 0
    @Published var statusText: String = "Not Jailbroken"
    @Published var currentStep: String = ""
    @Published var logLines: [String] = []
    @Published var showLog: Bool = false

    // UI-only settings
    @Published var tweakInjection = true
    @Published var installSileo = true
    @Published var installZebra = false
    @Published var enableSSH = true
    @Published var escapeSandbox = true

    // Weather overlay — active only while jailbroken (phase == .done)
    @Published var effect: WeatherEffect = .none

    private let defaults = UserDefaults.standard

    private var task: Task<Void, Never>?

    let deviceModel: String = {
        var systemInfo = utsname()
        uname(&systemInfo)
        return withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(cString: $0) }
        }
    }()

    func setEffect(_ e: WeatherEffect) {
        effect = e
        defaults.set(e.rawValue, forKey: "wave.effect")
    }

    init() {
        if let raw = UserDefaults.standard.string(forKey: "wave.effect"),
           let saved = WeatherEffect(rawValue: raw) {
            effect = saved
        }
    }

    func start() {
        guard phase != .running, phase != .done else { return }
        phase = .running
        progress = 0
        logLines = []
        statusText = "Jailbreaking..."
        currentStep = "Preparing..."
        append("Starting jailbreak...")

        task = Task { @MainActor in
            let steps: [(Double, String)] = [
                (0.12, "Checking device..."),
                (0.30, "Running exploit..."),
                (0.52, "Mounting filesystem..."),
                (0.70, "Installing bootstrap..."),
                (0.86, "Injecting tweaks..."),
                (1.00, "Finalizing...")
            ]
            for (p, label) in steps {
                try? await Task.sleep(nanoseconds: 700_000_000)
                if Task.isCancelled { return }
                currentStep = label
                append(label)
                withAnimation(.easeInOut(duration: 0.6)) { progress = p }
            }
            try? await Task.sleep(nanoseconds: 400_000_000)
            phase = .done
            statusText = "Jailbroken"
            currentStep = "Done"
            append("Jailbreak complete.")
        }
    }

    func reset() {
        task?.cancel()
        task = nil
        phase = .ready
        progress = 0
        statusText = "Not Jailbroken"
        currentStep = ""
        logLines = []
    }

    private func append(_ line: String) {
        logLines.append(line)
    }
}
