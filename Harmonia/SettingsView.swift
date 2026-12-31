import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    toggleRow("Tweak Injection", isOn: $state.tweakInjection)
                    toggleRow("Install Sileo", isOn: $state.installSileo)
                    toggleRow("Install Zebra", isOn: $state.installZebra)
                } header: {
                    sectionHeader("Jailbreak Options")
                }
                .listRowBackground(Color.jbCard)

                Section {
                    toggleRow("Enable SSH", isOn: $state.enableSSH)
                    toggleRow("Escape Sandbox", isOn: $state.escapeSandbox)
                } header: {
                    sectionHeader("Environment")
                }
                .listRowBackground(Color.jbCard)

                Section {
                    infoRow("Device", state.deviceModel)
                    infoRow("iOS", UIDevice.current.systemVersion)
                    infoRow("Version", "1.0")
                } header: {
                    sectionHeader("About")
                }
                .listRowBackground(Color.jbCard)
            }
            .scrollContentBackground(.hidden)
            .background(Color.jbBg.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.jbPurple)
                }
            }
            .preferredColorScheme(.dark)
        }
        .tint(Color.jbPurple)
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .textCase(nil)
    }

    private func toggleRow(_ title: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.white)
        }
        .tint(Color.jbPurple)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.white)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
        .font(.subheadline)
    }
}
