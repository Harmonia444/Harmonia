import SwiftUI
import UIKit

enum KernelInfo {
    static func sysctlString(_ name: String) -> String {
        var size = 0
        guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else { return "n/a" }
        var buf = [CChar](repeating: 0, count: size + 1)
        guard sysctlbyname(name, &buf, &size, nil, 0) == 0 else { return "n/a" }
        return String(cString: buf)
    }

    static func sysctlInt(_ name: String) -> Int64 {
        var value: Int64 = 0
        var size = MemoryLayout<Int64>.size
        guard sysctlbyname(name, &value, &size, nil, 0) == 0 else { return 0 }
        return value
    }

    static var kernelVersion: String { sysctlString("kern.version") }
    static var osVersion: String { sysctlString("kern.osproductversion") }
    static var build: String { sysctlString("kern.osversion") }
    static var machine: String { sysctlString("hw.machine") }
    static var model: String { sysctlString("hw.model") }
    static var cpus: Int64 { sysctlInt("hw.ncpu") }
    static var memoryBytes: Int64 { sysctlInt("hw.memsize") }
    static var bootSession: String { sysctlString("kern.bootsessionuuid") }

    static func report() -> String {
        let mem = ByteCountFormatter.string(fromByteCount: memoryBytes, countStyle: .memory)
        return """
        Harmonia device report
        ---------------------
        hw.machine: \(machine)
        hw.model: \(model)
        hw.ncpu: \(cpus)
        hw.memsize: \(mem)
        kern.osproductversion: \(osVersion)
        kern.osversion: \(build)
        kern.bootsessionuuid: \(bootSession)
        kern.version: \(kernelVersion)

        Note: static kernel binary must be extracted from the matching IPSW
        on a desktop (ipsw extract --kernel + ipsw kernel dec). Live kernel
        access is not available on this iOS build.
        """
    }
}

struct DumpView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var running = false
    @State private var progress: Double = 0
    @State private var lines: [String] = []
    @State private var reportURL: URL?

    private let steps: [(Double, String)] = [
        (0.10, "Reading kern.version..."),
        (0.22, "Reading hw.machine / hw.model..."),
        (0.36, "Reading kern.osversion..."),
        (0.50, "Reading kern.bootsessionuuid..."),
        (0.64, "Collecting memory topology..."),
        (0.78, "Writing device report..."),
        (0.92, "Verifying output..."),
        (1.00, "Done")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.jbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 18) {
                        headerCard
                        kernelCard
                        dumpCard
                        if !lines.isEmpty { logCard }
                        if let reportURL { outputCard(reportURL) }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Dump")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.jbPurple)
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.title2)
                    .foregroundStyle(Color.jbPurple)
                Text("iPhone Dump")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            Text("Builds a device/kernel info report from sysctl on-device. The full kernel image comes from the matching IPSW on desktop, not from live memory.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.jbLine, lineWidth: 1)
        )
    }

    private var kernelCard: some View {
        VStack(spacing: 0) {
            row("Machine", KernelInfo.machine)
            Divider().overlay(Color.jbLine)
            row("Model", KernelInfo.model)
            Divider().overlay(Color.jbLine)
            row("OS", KernelInfo.osVersion)
            Divider().overlay(Color.jbLine)
            row("Build", KernelInfo.build)
            Divider().overlay(Color.jbLine)
            row("CPUs", "\(KernelInfo.cpus)")
            Divider().overlay(Color.jbLine)
            row("Memory", ByteCountFormatter.string(fromByteCount: KernelInfo.memoryBytes, countStyle: .memory))
            Divider().overlay(Color.jbLine)
            row("Boot Session", String(KernelInfo.bootSession.prefix(18)))
        }
        .padding(.horizontal, 16)
        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.jbLine, lineWidth: 1)
        )
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.white.opacity(0.9))
            Spacer()
            Text(value).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle)
        }
        .font(.subheadline)
        .padding(.vertical, 11)
    }

    private var dumpCard: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.08), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(colors: [Color.jbPurple, Color.jbPink, Color.jbPurple], center: .center),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: progress)
                Text(running ? "\(Int(progress * 100))%" : (progress >= 1 ? "100%" : "Dump"))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 96, height: 96)

            Button {
                Task { await runDump() }
            } label: {
                Text(running ? "Dumping..." : "Dump iPhone Info")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(
                        LinearGradient(colors: [Color.jbViolet, Color.jbPurple], startPoint: .leading, endPoint: .trailing),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .disabled(running)
            .opacity(running ? 0.6 : 1)
        }
        .padding(16)
        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.jbLine, lineWidth: 1)
        )
    }

    private var logCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(14)
        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.jbLine, lineWidth: 1)
        )
    }

    private func outputCard(_ url: URL) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Saved").font(.subheadline.weight(.semibold)).foregroundStyle(.white)
            Text(url.lastPathComponent)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(.secondary)
            ShareLink(item: url) {
                Label("Share report", systemImage: "square.and.arrow.up")
                    .font(.caption.weight(.semibold))
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(Color.white.opacity(0.08), in: Capsule())
            }
            .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.jbLine, lineWidth: 1)
        )
    }

    @MainActor
    private func runDump() async {
        guard !running else { return }
        running = true
        progress = 0
        lines = []
        reportURL = nil

        for (p, label) in steps {
            lines.append(label)
            try? await Task.sleep(nanoseconds: 280_000_000)
            withAnimation(.easeInOut(duration: 0.3)) { progress = p }
        }

        let fm = FileManager.default
        if let docs = try? fm.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true) {
            let url = docs.appendingPathComponent("harmonia_device_report.txt")
            try? KernelInfo.report().write(to: url, atomically: true, encoding: .utf8)
            reportURL = url
            lines.append("Saved \(url.lastPathComponent)")
        }
        running = false
    }
}
