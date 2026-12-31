import SwiftUI

struct RootView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ZStack {
            HomeView()
            if state.phase == .done && state.effect != .none {
                WeatherOverlay(effect: state.effect)
                    .zIndex(50)
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
    }
}
