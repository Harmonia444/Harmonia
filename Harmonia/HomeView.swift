import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @State private var showSettings = false
    @State private var showDump = false
    @State private var showOffsets = false
    @State private var showOtherBS = false

    var body: some View {
        ZStack {
            background

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header
                    buttonArea
                    statusArea
                    featureGrid
                    deviceCard
                    if state.showLog { logCard }
                    footer
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(state)
        }
        .sheet(isPresented: $showDump) {
            DumpView()
                .environmentObject(state)
        }
        .sheet(isPresented: $showOffsets) {
            OffsetsView()
        }
        .sheet(isPresented: $showOtherBS) {
            OtherBSView()
        }
    }

    // MARK: Background

    private var background: some View {
        ZStack {
            Color.jbBg.ignoresSafeArea()
            RadialGradient(
                colors: [Color.jbViolet.opacity(0.55), Color.jbPurple.opacity(0.18), .clear],
                center: UnitPoint(x: 0.5, y: 0.30),
                startRadius: 10,
                endRadius: 330
            )
            .ignoresSafeArea()
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Wave by Cord")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Spacer()
            HStack(spacing: 10) {
                Button {
                    showDump = true
                } label: {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 38, height: 38)
                        .background(Color.white.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)

                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 38, height: 38)
                        .background(Color.white.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 10)
    }

    // MARK: Button

    private var buttonArea: some View {
        Button {
            switch state.phase {
            case .ready: state.start()
            case .done: state.reset()
            case .running: break
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Color.jbPurple.opacity(state.phase == .done ? 0.20 : 0.14))
                    .frame(width: 265, height: 265)
                    .blur(radius: 34)

                Circle()
                    .stroke(Color.white.opacity(0.07), lineWidth: 10)
                    .frame(width: 220, height: 220)

                Circle()
                    .trim(from: 0, to: state.phase == .done ? 1.0 : state.progress)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [Color.jbPurple, Color.jbPink, Color.jbPurple]),
                            center: .center,
                            startAngle: .degrees(0),
                            endAngle: .degrees(360)
                        ),
                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 220, height: 220)
                    .shadow(color: Color.jbPurple.opacity(0.8), radius: 12)
                    .animation(.easeInOut(duration: 0.6), value: state.progress)

                Circle()
                    .fill(Color(hex: 0x14121C))
                    .frame(width: 190, height: 190)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.10), Color.white.opacity(0.02)],
                                    startPoint: .top, endPoint: .bottom
                                ),
                                lineWidth: 1
                            )
                    )

                buttonContent
            }
            .frame(width: 265, height: 265)
            .contentShape(Circle())
            .padding(.top, 26)
            .padding(.bottom, 6)
        }
        .buttonStyle(.plain)
        .disabled(state.phase == .running)
    }

    @ViewBuilder
    private var buttonContent: some View {
        switch state.phase {
        case .ready:
            VStack(spacing: 8) {
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Text("Jailbreak")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
        case .running:
            VStack(spacing: 8) {
                Text("\(Int(state.progress * 100))%")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .monospacedDigit()
                Text(state.currentStep)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 140)
            }
        case .done:
            VStack(spacing: 8) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(Color.jbPurple)
                Text("Jailbroken")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
    }

    // MARK: Status

    private var statusArea: some View {
        VStack(spacing: 4) {
            Text(state.statusText)
                .font(.headline)
                .foregroundStyle(.white)
            Text("Semi-untethered — active until reboot")
                .font(.caption)
                .foregroundStyle(.secondary)
            if state.phase == .done {
                Button("Reset") {
                    withAnimation(.easeInOut(duration: 0.25)) { state.reset() }
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.jbPurple)
                .padding(.top, 6)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 22)
    }

    // MARK: Feature grid

    private var featureGrid: some View {
        HStack(spacing: 10) {
            featureButton(icon: "memorychip", title: "Dump Kernel") { showDump = true }
            featureButton(icon: "number", title: "Offsets") { showOffsets = true }
            featureButton(icon: "wrench.and.screwdriver", title: "Other BS") { showOtherBS = true }
        }
        .padding(.bottom, 16)
    }

    private func featureButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.jbPurple)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.jbLine, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: Device card

    private var deviceCard: some View {
        VStack(spacing: 0) {
            infoRow("Device", state.deviceModel)
            Divider().overlay(Color.jbLine)
            infoRow("iOS Version", UIDevice.current.systemVersion)
            Divider().overlay(Color.jbLine)
            infoRow("Architecture", "arm64e")
            Divider().overlay(Color.jbLine)
            infoRow("Scheme", "Semi-Untethered")
        }
        .padding(.horizontal, 16)
        .background(Color.jbCard, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.jbLine, lineWidth: 1)
        )
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.white.opacity(0.9))
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
        .font(.subheadline)
        .padding(.vertical, 12)
    }

    // MARK: Log card

    private var logCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Logs")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    withAnimation { state.showLog.toggle() }
                } label: {
                    Image(systemName: "chevron.up")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            ForEach(Array(state.logLines.enumerated()), id: \.offset) { _, line in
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
        .padding(.top, 14)
    }

    // MARK: Footer

    private var footer: some View {
        Button {
            withAnimation { state.showLog.toggle() }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: state.showLog ? "terminal.fill" : "terminal")
                Text(state.showLog ? "Hide Logs" : "Show Logs")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .padding(.top, 18)
    }
}
