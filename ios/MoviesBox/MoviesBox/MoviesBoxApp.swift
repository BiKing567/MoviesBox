import SwiftUI

@main
struct MoviesBoxApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 800, idealWidth: 1000, minHeight: 600, idealHeight: 800)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .help) {
                Link("Movies Box 帮助", destination: URL(string: "https://github.com/BiKing567/MoviesBox")!)
            }
        }
    }
}
