import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading {
                    ProgressView("加载中...")
                } else if let error = viewModel.error {
                    VStack(spacing: 16) {
                        Text("加载失败")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Button("重试") {
                            Task {
                                await viewModel.loadHomeData()
                            }
                        }
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(viewModel.sections) { section in
                                SectionView(section: section)
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Movies Box")
            .task {
                await viewModel.loadHomeData()
            }
            .refreshable {
                await viewModel.loadHomeData()
            }
        }
    }
}

struct SectionView: View {
    let section: HomeSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(section.title)
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                if section.hasMore {
                    Button("更多") {
                        
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }
            }
            .padding(.horizontal)
            
            if section.dataType == "BANNER_LIST" {
                BannerScrollView(items: section.items)
            } else {
                VodGridView(items: section.items)
            }
        }
    }
}

struct BannerScrollView: View {
    let items: [VodItem]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(items) { item in
                    NavigationLink(destination: DetailsView(vodItem: item)) {
                        BannerCard(item: item)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal)
        }
    }
}

struct BannerCard: View {
    let item: VodItem
    
    var body: some View {
        AsyncImage(url: URL(string: item.img)) { phase in
            switch phase {
            case .empty:
                Rectangle()
                    .foregroundColor(.gray.opacity(0.3))
                    .overlay(ProgressView())
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            case .failure:
                Rectangle()
                    .foregroundColor(.gray.opacity(0.3))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            @unknown default:
                EmptyView()
            }
        }
        .frame(width: 300, height: 170)
        .cornerRadius(12)
        .overlay(
            Text(item.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(8)
                .background(Color.black.opacity(0.6))
                .cornerRadius(8)
                .padding(8),
            alignment: .bottomLeading
        )
        .shadow(radius: 4)
    }
}

struct VodGridView: View {
    let items: [VodItem]
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(items) { item in
                NavigationLink(destination: DetailsView(vodItem: item)) {
                    VodCard(item: item)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal)
    }
}

struct VodCard: View {
    let item: VodItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            AsyncImage(url: URL(string: item.img)) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .foregroundColor(.gray.opacity(0.3))
                        .overlay(ProgressView())
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .foregroundColor(.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.gray)
                        )
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 110, height: 150)
            .cornerRadius(8)
            
            Text(item.title)
                .font(.caption)
                .lineLimit(2)
            
            if let episodes = item.episodes, !episodes.isEmpty {
                Text(episodes)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

class HomeViewModel: ObservableObject {
    @Published var sections: [HomeSection] = []
    @Published var isLoading = false
    @Published var error: Error?
    
    func loadHomeData() async {
        isLoading = true
        error = nil
        
        do {
            let data = try await ApiService.shared.getHomeData()
            await MainActor.run {
                self.sections = data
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
    HomeView()
}
