import SwiftUI

struct RootView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        HomeView()
            .preferredColorScheme(.dark)
    }
}
