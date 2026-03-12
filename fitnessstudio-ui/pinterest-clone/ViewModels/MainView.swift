import SwiftUI

struct MainView: View {
    var body: some View {
        TabView {
            ContentView()
                .tabItem {
                    Label("Početna", systemImage: "house")
                }

            Text("Druga stranica")
                .tabItem {
                    Label("Opcije", systemImage: "gear")
                }
        }
    }
}
