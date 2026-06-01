import SwiftUI

struct ClassificationView: View {
    @StateObject private var viewModel = ClassificationViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoadingOptions {
                    ProgressView("加载中...")
                } else if let error = viewModel.optionsError {
                    VStack(spacing: 16) {
                        Text("加载失败")
                            .font(.headline)
                        Text(error.localizedDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Button("重试") {
                            Task {
                                await viewModel.loadClassificationOptions()
                            }
                        }
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            ForEach(viewModel.options) { option in
                                ClassificationSectionView(option: option, selections: $viewModel.selections)
                            }
                            
                            Button(action: {
                                Task {
                                    await viewModel.loadClassificationList()
                                }
                            }) {
                                Text("搜索")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(10)
                            }
                            .padding(.top)
                        }
                        .padding()
                    }
                    
                    if !viewModel.results.isEmpty {
                        ScrollView {
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(viewModel.results) { item in
                                    NavigationLink(destination: DetailsView(vodItem: item)) {
                                        VodCard(item: item)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("分类")
            .task {
                await viewModel.loadClassificationOptions()
            }
        }
    }
}

struct ClassificationSectionView: View {
    let option: ClassificationOption
    @Binding var selections: [Int: String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(option.classificationTitle)
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(option.itemList) { item in
                    Button(action: {
                        selections[option.index] = item.value
                    }) {
                        Text(item.title)
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(
                                selections[option.index] == item.value 
                                    ? Color.blue 
                                    : Color.gray.opacity(0.2)
                            )
                            .foregroundColor(
                                selections[option.index] == item.value 
                                    ? .white 
                                    : .primary
                            )
                            .cornerRadius(8)
                    }
                }
            }
        }
    }
}

class ClassificationViewModel: ObservableObject {
    @Published var options: [ClassificationOption] = []
    @Published var results: [VodItem] = []
    @Published var selections: [Int: String] = [:]
    @Published var isLoadingOptions = false
    @Published var isLoadingResults = false
    @Published var optionsError: Error?
    @Published var resultsError: Error?
    
    func loadClassificationOptions() async {
        isLoadingOptions = true
        optionsError = nil
        
        do {
            let options = try await ApiService.shared.getClassificationOptions()
            await MainActor.run {
                self.options = options
                self.isLoadingOptions = false
                
                for option in options {
                    if let allItem = option.itemList.first(where: { $0.isAll }) {
                        self.selections[option.index] = allItem.value
                    }
                }
            }
        } catch {
            await MainActor.run {
                self.optionsError = error
                self.isLoadingOptions = false
            }
        }
    }
    
    func loadClassificationList() async {
        isLoadingResults = true
        resultsError = nil
        
        var params = [String](repeating: "", count: 8)
        for (index, value) in selections {
            if index < 8 {
                params[index] = value
            }
        }
        params[7] = "1"
        
        do {
            let results = try await ApiService.shared.getClassificationList(params: params)
            await MainActor.run {
                self.results = results
                self.isLoadingResults = false
            }
        } catch {
            await MainActor.run {
                self.resultsError = error
                self.isLoadingResults = false
            }
        }
    }
}

#Preview {
    ClassificationView()
}
