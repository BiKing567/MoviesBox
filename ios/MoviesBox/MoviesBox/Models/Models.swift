import Foundation

struct Site: Identifiable {
    let id = UUID()
    let index: Int
    let name: String
    let domain: String
}

struct VodItem: Identifiable {
    let id = UUID()
    let title: String
    let url: String
    let img: String
    let episodes: String?
    let tags: [String]?
}

struct HomeSection: Identifiable {
    let id = UUID()
    let title: String
    let hasMore: Bool
    let more: String?
    let dataType: String
    let vodItemType: String
    let items: [VodItem]
}

struct DramaItem: Identifiable {
    let id = UUID()
    let index: Int
    let title: String
    let url: String
    let selected: Bool
}

struct DramaList: Identifiable {
    let id = UUID()
    let listTitle: String
    let dramasItemList: [DramaItem]
}

struct RecommendItem: Identifiable {
    let id = UUID()
    let title: String
    let img: String
    let url: String
}

struct VodDetails: Identifiable {
    let id = UUID()
    let title: String
    let img: String
    let url: String
    let tagTitles: [String]
    let tagUrls: [String]
    let updateTime: String
    let score: String
    let introduction: String
    let dramasList: [DramaList]
    let recommendList: [RecommendItem]
}

struct PlayUrl: Identifiable {
    let id = UUID()
    let url: String
    let type: String
}

struct ClassificationOption: Identifiable {
    let id = UUID()
    let classificationTitle: String
    let multipleChoices: Bool
    let index: Int
    let itemList: [ClassificationItem]
}

struct ClassificationItem: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let isAll: Bool
}

struct ApiResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T?
    let error: String?
}
