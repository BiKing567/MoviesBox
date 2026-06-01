import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("首页", systemImage: "house")
                }
            
            ClassificationView()
                .tabItem {
                    Label("分类", systemImage: "square.grid.2x2")
                }
            
            SearchView()
                .tabItem {
                    Label("搜索", systemImage: "magnifyingglass")
                }
            
            MyView()
                .tabItem {
                    Label("我的", systemImage: "person")
                }
        }
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
}
