import SwiftUI

struct OffsetsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var scanning = false
    @State private var scanned = false
    @State private var progress: Double = 0
    @State private var rows: [(String, String)] = []

    private let labels = [
        "kernel_base",
        "kernel_slide",
        "proc_task",
        "proc_pid",
        "task_ro",
        "task_itk_space",
        "ipc_port_receiver",
        "fileproc_globals"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.jbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 10) {
                                Image(systemName: "number.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(Color.jbPurple)
                                Text("Offsets")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }
                            Text("Offset table layout. Values resolve from the kernelcache on desktop; none are available live on this iOS build.")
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

                        VStack(spacing: 0) {
                            ForEach(rows, id: \.0) { row in
                                HStack {
                                    Text(row.0)
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(.white.opacity(0.9))
                                    Spacer()
                                    Text(row.1)
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 10)
                                Divider().overlay(Color.jbLine)
                            }
                        }
                        .padding(.horizontal, 16)
                        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.jbLine, lineWidth: 1)
                        )

                        Button {
                            Task { await scan() }
                        } label: {
                            HStack {
                                if scanning { ProgressView().tint(.white) }
                                Text(scanning ? "Scanning..." : "Scan Offsets")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(
                                LinearGradient(colors: [Color.jbViolet, Color.jbPurple], startPoint: .leading, endPoint: .trailing),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                            .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                        .disabled(scanning)

                        if scanned {
                            Text("No kernel read primitive on iOS \(UIDevice.current.systemVersion) — values unresolved.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Offsets")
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

    @MainActor
    private func scan() async {
        guard !scanning else { return }
        scanning = true
        scanned = false
        rows = labels.map { ($0, "—") }
        for i in labels.indices {
            try? await Task.sleep(nanoseconds: 180_000_000)
            rows[i] = (labels[i], "0x0")
        }
        scanned = true
        scanning = false
    }
}

struct OtherBSView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var log: [String] = []

    private let actions: [(String, String)] = [
        ("arrow.clockwise", "Respring"),
        ("power", "Userspace Reboot"),
        ("trash", "Clear Cache"),
        ("square.stack.3d.up", "Rebuild Icon Cache"),
        ("exclamationmark.triangle", "Trigger Panic"),
        ("internaldrive", "Mount RootFS")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.jbBg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 14) {
                        VStack(spacing: 0) {
                            ForEach(Array(actions.enumerated()), id: \.offset) { index, item in
                                Button {
                                    run(item.1)
                                } label: {
                                    HStack(spacing: 14) {
                                        Image(systemName: item.0)
                                            .font(.body.weight(.medium))
                                            .frame(width: 26)
                                            .foregroundStyle(Color.jbPurple)
                                        Text(item.1)
                                            .font(.subheadline)
                                            .foregroundStyle(.white)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(.vertical, 14)
                                    .padding(.horizontal, 16)
                                }
                                .buttonStyle(.plain)
                                if index != actions.count - 1 {
                                    Divider().overlay(Color.jbLine).padding(.leading, 56)
                                }
                            }
                        }
                        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.jbLine, lineWidth: 1)
                        )

                        Text("UI actions only — no kernel access on iOS \(UIDevice.current.systemVersion).")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if !log.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(Array(log.enumerated()), id: \.offset) { _, line in
                                    Text(line)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.jbLine, lineWidth: 1)
                            )
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Other BS")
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

    private func run(_ name: String) {
        log.append("[\(name)] not available — no kernel access on this build")
    }
}
