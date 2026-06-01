import SwiftUI

struct DetailsView: View {
    let vodItem: VodItem
    @StateObject private var viewModel = DetailsViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let details = viewModel.details {
                    HStack(alignment: .top, spacing: 16) {
                        AsyncImage(url: URL(string: details.img)) { phase in
                            switch phase {
                            case .empty:
                                Rectangle()
                                    .foregroundColor(.gray.opacity(0.3))
                                    .frame(width: 120, height: 170)
                                    .overlay(ProgressView())
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                Rectangle()
                                    .foregroundColor(.gray.opacity(0.3))
                                    .frame(width: 120, height: 170)
                                    .overlay(
                                        Image(systemName: "photo")
                                            .foregroundColor(.gray)
                                    )
                            @unknown default:
                                EmptyView()
                            }
                        }
                        .frame(width: 120, height: 170)
                        .cornerRadius(8)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(details.title)
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            if !details.score.isEmpty {
                                Text(details.score)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            if !details.updateTime.isEmpty {
                                Text(details.updateTime)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Button(action: {
                                if let firstDramaList = details.dramasList.first,
                                   let firstDrama = firstDramaList.dramasItemList.first {
                                    Task {
                                        await viewModel.loadPlayUrl(url: firstDrama.url)
                                    }
                                }
                            }) {
                                HStack {
                                    Image(systemName: "play.fill")
                                    Text("立即播放")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.blue)
                                .cornerRadius(8)
                            }
                        }
                        
                        Spacer()
                    }
                    
                    if !details.tagTitles.isEmpty {
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 80))
                        ], spacing: 8) {
                            ForEach(Array(details.tagTitles.enumerated()), id: \.offset) { index, tag in
                                Text(tag)
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(4)
                            }
                        }
                    }
                    
                    if !details.introduction.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("简介")
                                .font(.headline)
                            Text(details.introduction)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineLimit(nil)
                        }
                    }
                    
                    ForEach(details.dramasList) { dramaList in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(dramaList.listTitle)
                                .font(.headline)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 8) {
                                ForEach(dramaList.dramasItemList) { drama in
                                    Button(action: {
                                        Task {
                                            await viewModel.loadPlayUrl(url: drama.url)
                                        }
                                    }) {
                                        Text(drama.title)
                                            .font(.caption)
                                            .padding(.vertical, 8)
                                            .frame(maxWidth: .infinity)
                                            .background(Color.gray.opacity(0.2))
                                            .cornerRadius(4)
                                    }
                                }
                            }
                        }
                    }
                    
                    if !details.recommendList.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("推荐")
                                .font(.headline)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(details.recommendList) { recommend in
                                    NavigationLink(destination: DetailsView(vodItem: VodItem(
                                        title: recommend.title,
                                        url: recommend.url,
                                        img: recommend.img,
                                        episodes: nil,
                                        tags: nil
                                    ))) {
                                        VodCard(item: VodItem(
                                            title: recommend.title,
                                            url: recommend.url,
                                            img: recommend.img,
                                            episodes: nil,
                                            tags: nil
                                        ))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                    }
                } else if viewModel.isLoading {
                    ProgressView("加载中...")
                        .frame(maxWidth: .infinity)
                } else if let error = viewModel.error {
                    VStack(spacing: 16) {
                        Text("加载失败")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Button("重试") {
                            Task {
                                await viewModel.loadDetails(url: vodItem.url)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
        }
        .navigationTitle(vodItem.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $viewModel.playUrl) { playUrl in
            PlayerView(playUrl: playUrl)
        }
        .task {
            await viewModel.loadDetails(url: vodItem.url)
        }
    }
}

class DetailsViewModel: ObservableObject {
    @Published var details: VodDetails?
    @Published var isLoading = false
    @Published var error: Error?
    @Published var playUrl: PlayUrl?
    
    func loadDetails(url: String) async {
        isLoading = true
        error = nil
        
        do {
            let details = try await ApiService.shared.getDetails(url: url)
            await MainActor.run {
                self.details = details
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.error = error
                self.isLoading = false
            }
        }
    }
    
    func loadPlayUrl(url: String) async {
        do {
            let playUrls = try await ApiService.shared.getPlayUrl(url: url)
            if let firstPlayUrl = playUrls.first {
                await MainActor.run {
                    self.playUrl = firstPlayUrl
                }
            }
        } catch {
            print("Load play url error: \(error)")
        }
    }
}

extension PlayUrl: Identifiable {}

#Preview {
    NavigationStack {
        DetailsView(vodItem: VodItem(
            title: "测试电影",
            url: "test_url",
            img: "test_img_url",
            episodes: "更新至第10集",
            tags: nil
        ))
    }
}
