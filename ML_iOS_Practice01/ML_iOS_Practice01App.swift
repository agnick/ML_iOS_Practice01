import SwiftUI

@main
struct ML_iOS_Practice01App: App {
    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: ContentViewModel())
        }
    }
}
