import SwiftUI

struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading {
                    ProgressView("搜索中...")
                } else if let error = viewModel.error {
                    VStack(spacing: 16) {
                        Text("搜索失败")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                } else if viewModel.searchResults.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("搜索您想看的影视")
                            .font(.headline)
                        Text("在上方输入关键词开始搜索")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                } else {
                    ScrollView {
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(viewModel.searchResults) { item in
                                NavigationLink(destination: DetailsView(vodItem: item)) {
                                    VodCard(item: item)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top)
                    }
                }
            }
            .navigationTitle("搜索")
            .searchable(text: $searchText, prompt: "请输入搜索关键词")
            .onSubmit(of: .search) {
                Task {
                    await viewModel.search(keyword: searchText)
                }
            }
        }
    }
}

class SearchViewModel: ObservableObject {
    @Published var searchResults: [VodItem] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    func search(keyword: String) async {
        guard !keyword.isEmpty else { return }
        
        isLoading = true
        error = nil
        
        do {
            let results = try await ApiService.shared.search(keyword: keyword)
            await MainActor.run {
                self.searchResults = results
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.error = error
                self.isLoading = false
            }
        }
    }
}

#Preview {
    SearchView()
}
